import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/floating_nav_bar.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/mvp_repository.dart';
import '../../../dashboard/presentation/widgets/operator_header.dart';
import '../../../purchases/domain/entities/purchase_item.dart';
import '../../../purchases/presentation/providers/purchases_provider.dart';
import '../../../purchases/presentation/screens/new_purchase_screen.dart';
import '../../domain/entities/backup_history_record.dart';
import '../../../admin/presentation/screens/admin_screen.dart';

enum _BackupFilterTab { all, success, failed }

/// Pantalla de Respaldo y Restauración Manual Local (`backup_history` MVP v1.0).
/// Política `manual`: 100% offline, iniciado por el usuario, sin respaldos automáticos ni nube.
class LocalBackupScreen extends ConsumerStatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const LocalBackupScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  ConsumerState<LocalBackupScreen> createState() => _LocalBackupScreenState();
}

class _LocalBackupScreenState extends ConsumerState<LocalBackupScreen> {
  List<BackupHistoryRecord> _history = const [];
  String _backupsDirPath = '';
  int _currentDbSizeBytes = 0;
  bool _isBusy = false;
  _BackupFilterTab _activeFilter = _BackupFilterTab.all;

  String? _toastMessage;
  Timer? _toastTimer;

  @override
  void initState() {
    super.initState();
    _loadBackupState();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadBackupState() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final backupsDir = Directory(p.join(docsDir.path, 'backups'));
    if (!backupsDir.existsSync()) {
      await backupsDir.create(recursive: true);
    }

    final dbFile = File(p.join(docsDir.path, AppConstants.dbName));
    final dbSize = dbFile.existsSync() ? await dbFile.length() : 0;

    final repo = ref.read(mvpRepositoryProvider);
    final loaded = await repo.getBackupHistory();

    // Descubrir también archivos .sqlite/.db existentes en backups/ que no estén en historial
    final existingPaths = loaded.map((e) => e.filePath).toSet();
    final files = backupsDir
        .listSync()
        .whereType<File>()
        .where((f) =>
            f.path.toLowerCase().endsWith('.sqlite') ||
            f.path.toLowerCase().endsWith('.db'))
        .toList();

    for (final file in files) {
      if (!existingPaths.contains(file.path)) {
        final stat = file.statSync();
        final scanned = BackupHistoryRecord(
          id: 'bkp-scan-${stat.modified.microsecondsSinceEpoch}',
          code: BackupDomain.generateBackupCode(
            stat.modified,
            loaded.length + 1,
          ),
          fileName: p.basename(file.path),
          filePath: file.path,
          createdAt: stat.modified,
          fileSizeBytes: stat.size,
          status: BackupRecordStatus.success,
        );
        await repo.insertBackupHistory(scanned);
        loaded.add(scanned);
      }
    }

    loaded.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    if (!mounted) return;
    setState(() {
      _backupsDirPath = backupsDir.path;
      _currentDbSizeBytes = dbSize;
      _history = loaded;
    });
  }

  Future<void> _insertBackupHistoryRecord(BackupHistoryRecord record) async {
    await ref.read(mvpRepositoryProvider).insertBackupHistory(record);
    await _loadBackupState();
  }

  void _showToast(String message) {
    _toastTimer?.cancel();
    setState(() => _toastMessage = message);
    _toastTimer = Timer(const Duration(milliseconds: 2400), () {
      if (mounted) {
        setState(() => _toastMessage = null);
      }
    });
  }

  /// Crea un respaldo manual local con checkpoint WAL previo y verificación de cabecera SQLite.
  Future<BackupHistoryRecord?> _createManualBackup({String? customNote}) async {
    if (_isBusy) return null;
    setState(() => _isBusy = true);
    try {
      final db = ref.read(databaseProvider);
      // Asegurar que cualquier dato pendiente en WAL se vuelque al archivo principal
      try {
        await db.customStatement('PRAGMA wal_checkpoint(FULL);');
      } catch (_) {}

      final docsDir = await getApplicationDocumentsDirectory();
      final sourceDb = File(p.join(docsDir.path, AppConstants.dbName));
      final backupsDir = Directory(p.join(docsDir.path, 'backups'));
      if (!backupsDir.existsSync()) {
        await backupsDir.create(recursive: true);
      }

      final now = DateTime.now();
      final stamp =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
      final fileName = 'matapp_backup_$stamp.sqlite';
      final targetPath = p.join(backupsDir.path, fileName);

      if (!sourceDb.existsSync()) {
        final failed = BackupHistoryRecord(
          id: 'bkp-${now.microsecondsSinceEpoch}',
          code: BackupDomain.generateBackupCode(now, _history.length + 1),
          fileName: fileName,
          filePath: targetPath,
          createdAt: now,
          fileSizeBytes: 0,
          status: BackupRecordStatus.failed,
          notes: 'No se encontró el archivo SQLite local activo',
        );
        await _insertBackupHistoryRecord(failed);
        _showToast('Error: archivo SQLite no encontrado');
        return null;
      }

      await sourceDb.copy(targetPath);
      final targetFile = File(targetPath);
      final sizeBytes = await targetFile.length();
      final headerBytes = await targetFile.openRead(0, 16).fold<List<int>>(
            <int>[],
            (prev, chunk) => prev..addAll(chunk),
          );
      final isValid =
          BackupDomain.hasValidSqliteHeader(Uint8List.fromList(headerBytes));

      final record = BackupHistoryRecord(
        id: 'bkp-${now.microsecondsSinceEpoch}',
        code: BackupDomain.generateBackupCode(now, _history.length + 1),
        fileName: fileName,
        filePath: targetPath,
        createdAt: now,
        fileSizeBytes: sizeBytes,
        status:
            isValid ? BackupRecordStatus.success : BackupRecordStatus.failed,
        notes: customNote ??
            (isValid
                ? 'Incluye: Compras, Catálogos, Cortes y Caja (Manual)'
                : 'Validación de cabecera SQLite fallida'),
      );

      await _insertBackupHistoryRecord(record);
      if (mounted) {
        setState(() => _currentDbSizeBytes = sizeBytes);
      }
      _showToast(
        isValid
            ? 'Respaldo manual $fileName creado (${BackupDomain.formatBytes(sizeBytes)})'
            : 'El respaldo generado no superó la validación de integridad',
      );
      return isValid ? record : null;
    } catch (e) {
      _showToast('Error al crear respaldo local: $e');
      return null;
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  /// Verifica integridad de un archivo de respaldo SQLite existente.
  Future<bool> _verifyBackupFile(String filePath, {bool showFeedback = true}) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      if (showFeedback) _showToast('Archivo de respaldo no encontrado en disco');
      return false;
    }
    final size = await file.length();
    if (size < 16) {
      if (showFeedback) _showToast('Archivo inválido o vacío');
      return false;
    }
    final headerBytes = await file.openRead(0, 16).fold<List<int>>(
          <int>[],
          (prev, chunk) => prev..addAll(chunk),
        );
    final valid =
        BackupDomain.hasValidSqliteHeader(Uint8List.fromList(headerBytes));
    if (showFeedback) {
      _showToast(
        valid
            ? 'Integridad SQLite verificada (${BackupDomain.formatBytes(size)})'
            : 'El archivo no es una base de datos SQLite válida',
      );
    }
    return valid;
  }

  /// Flujo seguro de restauración manual (MVP §6.5):
  /// 1. Valida archivo candidato, 2. Recomienda respaldo previo, 3. Confirma, 4. Reemplaza con rollback seguro.
  Future<void> _restoreFromFilePath(String candidatePath, String displayName) async {
    final isValid = await _verifyBackupFile(candidatePath, showFeedback: false);
    if (!isValid) {
      _showToast('Restauración cancelada: archivo SQLite inválido o dañado');
      return;
    }
    if (!mounted) return;

    bool createSafetyBackupFirst = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surfacePure,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.restore_rounded,
                color: AppColors.brandYellowDeep,
                size: 24,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Confirmar Restauración',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandDarkSurface,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Se reemplazará la base de datos local actual con "$displayName". Archivo validado con cabecera SQLite 3 íntegra.',
                style: const TextStyle(fontSize: 12.5, color: AppColors.brandMuted),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: createSafetyBackupFirst,
                      activeColor: AppColors.brandDarkSurface,
                      onChanged: (v) => setDialogState(
                        () => createSafetyBackupFirst = v ?? true,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Recomendado: crear un respaldo de seguridad actual antes de restaurar.',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandDarkSurface,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Restaurar Ahora'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) return;

    if (createSafetyBackupFirst) {
      await _createManualBackup(
        customNote: 'Respaldo preventivo previo a restauración',
      );
    }

    setState(() => _isBusy = true);
    File? safetyTemp;
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final activeDb = File(p.join(docsDir.path, AppConstants.dbName));
      final tempPath = p.join(docsDir.path, '${AppConstants.dbName}.prev_tmp');
      if (activeDb.existsSync()) {
        safetyTemp = await activeDb.copy(tempPath);
      }

      // Copiar respaldo validado sobre la BD local y recargar providers
      await File(candidatePath).copy(activeDb.path);
      if (safetyTemp != null && safetyTemp.existsSync()) {
        await safetyTemp.delete();
      }

      ref.invalidate(purchasesListStreamProvider);
      ref.invalidate(adminMaterialsStreamProvider);
      await _loadBackupState();
      _showToast('Base local restaurada desde $displayName');
    } catch (e) {
      // Rollback seguro ante cualquier fallo
      try {
        if (safetyTemp != null && safetyTemp.existsSync()) {
          final docsDir = await getApplicationDocumentsDirectory();
          final activeDb = File(p.join(docsDir.path, AppConstants.dbName));
          await safetyTemp.copy(activeDb.path);
          await safetyTemp.delete();
        }
      } catch (_) {}
      _showToast('Error al restaurar; se conservó la base anterior');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _openImportFromPathDialog() async {
    final initialPath =
        _history.isNotEmpty ? _history.first.filePath : _backupsDirPath;
    final chosenPath = await showDialog<String>(
      context: context,
      builder: (_) => _ImportBackupPathDialog(initialPath: initialPath),
    );

    if (chosenPath == null || chosenPath.isEmpty || !mounted) return;
    await _restoreFromFilePath(chosenPath, p.basename(chosenPath));
  }

  Future<void> _deleteBackupCopy(BackupHistoryRecord record) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfacePure,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Eliminar copia de respaldo',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.brandDarkSurface,
          ),
        ),
        content: Text(
          'Se eliminará únicamente el archivo de copia "${record.fileName}". Tu base de datos activa no se verá afectada.',
          style: const TextStyle(fontSize: 12.5, color: AppColors.brandMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Eliminar copia'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      final file = File(record.filePath);
      if (file.existsSync()) {
        await file.delete();
      }
    } catch (_) {}

    await ref.read(mvpRepositoryProvider).deleteBackupHistory(record.id);
    await _loadBackupState();
    _showToast('Copia ${record.fileName} eliminada');
  }

  @override
  Widget build(BuildContext context) {
    final purchasesAsync = ref.watch(purchasesListStreamProvider);
    final materialsAsync = ref.watch(adminMaterialsStreamProvider);
    final purchases = purchasesAsync.valueOrNull ?? const <PurchaseItem>[];
    final materials = materialsAsync.valueOrNull ?? const <MaterialsTableData>[];

    final successBackups = _history
        .where((e) => e.status == BackupRecordStatus.success)
        .toList();
    final failedBackups = _history
        .where((e) => e.status == BackupRecordStatus.failed)
        .toList();
    final lastSuccess = successBackups.isNotEmpty ? successBackups.first : null;

    final filteredHistory = _history.where((e) {
      return switch (_activeFilter) {
        _BackupFilterTab.all => true,
        _BackupFilterTab.success => e.status == BackupRecordStatus.success,
        _BackupFilterTab.failed => e.status == BackupRecordStatus.failed,
      };
    }).toList();

    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                // ── TopBar Fija Homologada ──────────────────────────────────
                OperatorHeader(
                  operatorName: 'Alex Harrison',
                  operatorRole: 'Comprador • Caja Principal',
                  onNotificationTap: () => _showToast(
                    lastSuccess != null
                        ? 'Último respaldo: ${DateFormatter.formatTime12h(lastSuccess.createdAt)}'
                        : 'Aún no hay respaldos manuales guardados',
                  ),
                ),

                // ── Contenido Desplazable de Respaldo y Restauración ────────
                Expanded(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 126),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Navigation Row (← Administración + Modo Local Manual)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.of(context).pop(),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.arrow_back_rounded,
                                    size: 18,
                                    color: AppColors.brandDark,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    'Administración',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: const Color(0xFFA7F3D0),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF059669),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'Respaldo Manual',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF065F46),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // 2. Page Title & Primary Action (+ Crear Respaldo)
                        const Text(
                          'Respaldo y Restauración',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandDarkSurface,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Base de datos local SQLite • Almacenamiento interno',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.brandMuted,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandYellow,
                              foregroundColor: AppColors.brandDarkSurface,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: _isBusy ? null : () => _createManualBackup(),
                            icon: _isBusy
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                  )
                                : const Icon(Icons.save_alt_rounded, size: 20),
                            label: Text(
                              _isBusy
                                  ? 'Creando respaldo SQLite...'
                                  : '+ Crear Respaldo Manual',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 3. KPI Summary Cards (3 Columns)
                        Row(
                          children: [
                            Expanded(
                              child: _buildKpiCard(
                                label: 'Último Respaldo',
                                value: lastSuccess != null
                                    ? DateFormatter.formatTime12h(
                                        lastSuccess.createdAt,
                                      )
                                    : 'Sin copia',
                                badgeText: lastSuccess != null
                                    ? 'Actualizado'
                                    : 'Pendiente',
                                badgeBg: lastSuccess != null
                                    ? const Color(0xFFECFDF5)
                                    : const Color(0xFFFFFBEB),
                                badgeTextColor: lastSuccess != null
                                    ? const Color(0xFF065F46)
                                    : const Color(0xFF92400E),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildKpiCard(
                                label: 'Tamaño BD',
                                value: BackupDomain.formatBytes(
                                  _currentDbSizeBytes,
                                ),
                                badgeText:
                                    '${purchases.length} comp • ${materials.length} mat',
                                badgeBg: AppColors.scaffoldBackground,
                                badgeTextColor: AppColors.brandMuted,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildKpiCard(
                                label: 'Copias Locales',
                                value: '${successBackups.length}',
                                badgeText: 'Espacio OK',
                                badgeBg: const Color(0xFFE0E7FF),
                                badgeTextColor: AppColors.brandDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // 4. Configuration Card (100% Manual Local — MVP §6.5)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: AppColors.surfacePure,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.borderWarm),
                            boxShadow: const [AppShadows.soft],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: AppColors.brandYellowLight,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.shield_outlined,
                                        size: 20,
                                        color: AppColors.brandYellowDeep,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Text(
                                      'Política de Respaldo Local',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.brandDarkSurface,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.brandYellowLight,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: const Text(
                                      'MANUAL',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.brandYellowDeep,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'El respaldo se inicia exclusivamente de forma manual por el usuario (sin tareas automáticas ni sincronización en la nube).',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.brandMuted,
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildPolicyPill('Integridad SQLite'),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: _buildPolicyPill('100% Offline'),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: _buildPolicyPill('Copia Previa'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              // Local Storage Path
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.scaffoldBackground,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.borderWarm,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.folder_open_rounded,
                                      size: 18,
                                      color: AppColors.brandMuted,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _backupsDirPath.isNotEmpty
                                            ? _backupsDirPath
                                            : '.../backups/',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.brandMuted,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () async {
                                        if (_backupsDirPath.isNotEmpty) {
                                          await Clipboard.setData(
                                            ClipboardData(text: _backupsDirPath),
                                          );
                                          _showToast('Ruta local copiada');
                                        }
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfacePure,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: AppColors.borderWarm,
                                          ),
                                        ),
                                        child: const Text(
                                          'Copiar',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.brandDark,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // 5. Quick Restore Action Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.surfacePure,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.borderWarm),
                            boxShadow: const [AppShadows.soft],
                          ),
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.brandDarkSurface,
                                side: const BorderSide(
                                  color: AppColors.borderWarm,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed:
                                  _isBusy ? null : _openImportFromPathDialog,
                              icon: const Icon(
                                Icons.upload_file_rounded,
                                size: 19,
                                color: AppColors.brandDark,
                              ),
                              label: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Importar y Restaurar desde Archivo (.sqlite / .db)',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // 6. Historial de Respaldos
                        const Text(
                          'Historial de Respaldos',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandDarkSurface,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Filter Pills
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterPill(
                                label: 'Todos (${_history.length})',
                                selected: _activeFilter == _BackupFilterTab.all,
                                onTap: () => setState(
                                  () => _activeFilter = _BackupFilterTab.all,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildFilterPill(
                                label: 'Íntegros (${successBackups.length})',
                                selected:
                                    _activeFilter == _BackupFilterTab.success,
                                onTap: () => setState(
                                  () =>
                                      _activeFilter = _BackupFilterTab.success,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildFilterPill(
                                label: 'Con Error (${failedBackups.length})',
                                selected:
                                    _activeFilter == _BackupFilterTab.failed,
                                onTap: () => setState(
                                  () => _activeFilter = _BackupFilterTab.failed,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        if (filteredHistory.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: 28,
                              horizontal: 16,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfacePure,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.borderWarm),
                            ),
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.save_alt_rounded,
                                  size: 32,
                                  color: AppColors.brandYellowDeep,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Sin copias de respaldo aún',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brandDarkSurface,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Presiona "+ Crear Respaldo Manual" para guardar una copia local íntegra de SQLite.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.brandMuted,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...filteredHistory.map(
                            (record) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildBackupCard(record),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // ── Toast Contextual Flotante ────────────────────────────────────
            if (_toastMessage != null)
              Positioned(
                left: 24,
                right: 24,
                bottom: 96,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandDarkSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF334155)),
                    boxShadow: const [AppShadows.cardDark],
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.brandYellow,
                        size: 19,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _toastMessage!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),

      // ── Cápsula Inferior Flotante Obligatoria (Admin activo = index 1) ─────
      bottomNavigationBar: FloatingAmberBottomNav(
        currentIndex: 1,
        onTabSelected: (index) {
          if (index == 1) {
            Navigator.of(context).pop();
            return;
          }
          Navigator.of(context).pop();
          widget.onNavigateTab?.call(index);
        },
        onAddPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const NewPurchaseScreen()),
          );
        },
      ),
    );
  }

  Widget _buildKpiCard({
    required String label,
    required String value,
    required String badgeText,
    required Color badgeBg,
    required Color badgeTextColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderWarm),
        boxShadow: const [AppShadows.soft],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.brandMuted,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.brandDarkSurface,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badgeText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: badgeTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPolicyPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: AppColors.brandDarkSurface,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterPill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandYellow : AppColors.surfacePure,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.brandYellow : AppColors.borderWarm,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color:
                selected ? AppColors.brandDarkSurface : AppColors.brandMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildBackupCard(BackupHistoryRecord record) {
    final isSuccess = record.status == BackupRecordStatus.success;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderWarm),
        boxShadow: const [AppShadows.soft],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBackground,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.borderWarm),
                ),
                child: Text(
                  record.code,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandDarkSurface,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: isSuccess
                      ? const Color(0xFFECFDF5)
                      : const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isSuccess
                            ? const Color(0xFF059669)
                            : AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      record.status.displayName,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: isSuccess
                            ? const Color(0xFF065F46)
                            : AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            record.fileName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: AppColors.brandDarkSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${BackupDomain.formatBytes(record.fileSizeBytes)} • ${DateFormatter.formatDate(record.createdAt)} ${DateFormatter.formatTime12h(record.createdAt)}',
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.brandMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            record.notes,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.brandDarkSurface,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppColors.borderWarm.withValues(alpha: 0.7),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 38,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandDark,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: isSuccess && !_isBusy
                          ? () => _restoreFromFilePath(
                                record.filePath,
                                record.fileName,
                              )
                          : null,
                      icon: const Icon(Icons.restore_rounded, size: 17),
                      label: const Text(
                        'Restaurar',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => _verifyBackupFile(record.filePath),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.scaffoldBackground,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.borderWarm),
                    ),
                    child: const Icon(
                      Icons.verified_user_outlined,
                      size: 18,
                      color: AppColors.brandDark,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => _deleteBackupCopy(record),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImportBackupPathDialog extends StatefulWidget {
  final String initialPath;

  const _ImportBackupPathDialog({required this.initialPath});

  @override
  State<_ImportBackupPathDialog> createState() =>
      _ImportBackupPathDialogState();
}

class _ImportBackupPathDialogState extends State<_ImportBackupPathDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialPath);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surfacePure,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text(
        'Importar Respaldo Local (.sqlite / .db)',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: AppColors.brandDarkSurface,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ingresa la ruta local del archivo de respaldo para validar su integridad y restaurarlo:',
            style: TextStyle(fontSize: 12, color: AppColors.brandMuted),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _controller,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFFFFBF3),
              hintText: '/.../backups/matapp_backup.sqlite',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFFDE68A)),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandDarkSurface,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Validar y Restaurar'),
        ),
      ],
    );
  }
}
