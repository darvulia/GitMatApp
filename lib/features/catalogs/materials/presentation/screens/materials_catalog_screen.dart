import 'dart:async';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/database/app_database.dart';
import '../../../../../core/database/database_provider.dart';
import '../../../../../core/utils/date_formatter.dart';
import '../../../../../core/utils/number_formatter.dart';
import '../../../../../core/widgets/floating_nav_bar.dart';
import '../../../data/repositories/catalogs_repository.dart';
import '../../../../dashboard/presentation/widgets/operator_header.dart';
import '../../../../purchases/domain/entities/purchase_item.dart';
import '../../../../purchases/presentation/providers/purchases_provider.dart';
import '../../../../purchases/presentation/screens/new_purchase_screen.dart';
import '../widgets/material_catalog_card.dart';
import '../widgets/material_form_modal.dart';
import '../../../../admin/presentation/screens/admin_screen.dart';

class _MaterialExtraMeta {
  final String code;
  final String description;
  final double defaultShrinkagePct;
  final int salePricePerKgCents;
  final String classificationLabel; // No Ferroso, Ferroso, Aleaciones
  final DateTime updatedAt;

  const _MaterialExtraMeta({
    required this.code,
    required this.description,
    required this.defaultShrinkagePct,
    this.salePricePerKgCents = 0,
    required this.classificationLabel,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'code': code,
        'description': description,
        'defaultShrinkagePct': defaultShrinkagePct,
        'classificationLabel': classificationLabel,
        'updatedAt': updatedAt.toIso8601String(),
      };

}

class MaterialsCatalogScreen extends ConsumerStatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const MaterialsCatalogScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  ConsumerState<MaterialsCatalogScreen> createState() => _MaterialsCatalogScreenState();
}

class _MaterialsCatalogScreenState extends ConsumerState<MaterialsCatalogScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategoryFilter = 'all'; // all, no-ferroso, ferroso
  Map<int, _MaterialExtraMeta> _extraMetaMap = const {};

  String? _toastMessage;
  bool _toastIsError = false;
  Timer? _toastTimer;

  @override
  void initState() {
    super.initState();
    _loadExtraMetadata();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  final Map<int, String> _catalogUuidByLegacyId = {};

  Future<void> _loadExtraMetadata() async {
    final db = ref.read(databaseProvider);
    final catalogRows = await db.select(db.catalogMaterials).get();
    final classRows = await db.select(db.materialClassifications).get();
    final legacyRows = await db.select(db.materialsTable).get();
    final classNameById = {for (final c in classRows) c.id: c.name};
    final parsed = <int, _MaterialExtraMeta>{};
    _catalogUuidByLegacyId.clear();

    for (final legacy in legacyRows) {
      CatalogMaterial? matched;
      for (final c in catalogRows) {
        if (c.name.trim().toLowerCase() == legacy.name.trim().toLowerCase()) {
          matched = c;
          break;
        }
      }
      matched ??= catalogRows.where((c) {
        final code = (c.code ?? '').toUpperCase();
        final type = legacy.materialType.toLowerCase();
        if (type == 'cobre' && code == 'CU-01') return true;
        if (type == 'bronce' && code == 'BZ-01') return true;
        if (type == 'aluminio' && code == 'AL-01') return true;
        if (type == 'acero' && code == 'FE-01') return true;
        return false;
      }).firstOrNull;

      if (matched != null) {
        _catalogUuidByLegacyId[legacy.id] = matched.id;
        final clsName = classNameById[matched.classificationId] ?? 'No Ferrosos';
        final uiClassLabel = clsName.toLowerCase().contains('aleacion')
            ? 'Aleaciones'
            : clsName.toLowerCase().contains('ferroso') &&
                    !clsName.toLowerCase().contains('no ferroso')
                ? 'Ferroso'
                : 'No Ferroso';
        parsed[legacy.id] = _MaterialExtraMeta(
          code: matched.code ?? 'MAT-${legacy.id}',
          description: matched.description ?? '',
          defaultShrinkagePct: matched.defaultShrinkagePct,
          salePricePerKgCents: matched.salePricePerKgCents,
          classificationLabel: uiClassLabel,
          updatedAt: DateTime.tryParse(matched.updatedAt) ?? legacy.createdAt,
        );
      }
    }
    if (!mounted) return;
    setState(() => _extraMetaMap = parsed);
  }

  Future<void> _saveExtraMetadata(
    int materialId,
    _MaterialExtraMeta meta, {
    required bool isNewRecord,
    required double pricePerKg,
    required bool isActive,
  }) async {
    final db = ref.read(databaseProvider);
    final catalogsRepo = ref.read(catalogsRepositoryProvider);
    final legacy = await (db.select(db.materialsTable)
          ..where((t) => t.id.equals(materialId)))
        .getSingleOrNull();
    final classifications = await catalogsRepo.getMaterialClassifications();

    String resolveClassificationId(String label) {
      final lower = label.toLowerCase();
      for (final c in classifications) {
        final cname = c.name.toLowerCase();
        if (lower.contains('aleacion') && cname.contains('aleacion')) {
          return c.id;
        }
        if (lower.contains('ferroso') &&
            !lower.contains('no ferroso') &&
            cname.contains('ferroso') &&
            !cname.contains('no ferroso')) {
          return c.id;
        }
        if (lower.contains('no ferroso') && cname.contains('no ferroso')) {
          return c.id;
        }
      }
      return classifications.first.id;
    }

    final matType = (legacy?.materialType ?? '').toLowerCase();
    final iconName = switch (matType) {
      'cobre' => 'bolt',
      'bronce' => 'hexagon',
      'aluminio' => 'view_in_ar',
      'acero' => 'precision_manufacturing',
      _ => 'category',
    };

    final existingUuid = isNewRecord ? null : _catalogUuidByLegacyId[materialId];
    final savedUuid = await catalogsRepo.upsertCatalogMaterial(
      id: existingUuid,
      classificationId: resolveClassificationId(meta.classificationLabel),
      code: meta.code,
      name: legacy?.name ?? meta.code,
      description: meta.description,
      qualityLabel: matType == 'cobre' ? 'Primera' : 'Estándar',
      iconName: iconName,
      defaultShrinkagePct: meta.defaultShrinkagePct,
      isActive: isActive,
      initialPricePerKgCents: (pricePerKg * 100).round(),
      salePricePerKgCents: meta.salePricePerKgCents,
    );
    _catalogUuidByLegacyId[materialId] = savedUuid;
    if (mounted) {
      final updated = Map<int, _MaterialExtraMeta>.from(_extraMetaMap);
      updated[materialId] = meta;
      setState(() => _extraMetaMap = updated);
    }
  }

  _MaterialExtraMeta _resolveMeta(MaterialsTableData mat) {
    final saved = _extraMetaMap[mat.id];
    if (saved != null) return saved;

    switch (mat.materialType.toLowerCase()) {
      case 'cobre':
        return _MaterialExtraMeta(
          code: 'MAT-CU-${mat.id.toString().padLeft(2, '0')}',
          description: 'Pureza ~99.9% • Cable pelado y tubo limpio',
          defaultShrinkagePct: 1.2,
          classificationLabel: 'No Ferroso',
          updatedAt: mat.createdAt,
        );
      case 'aluminio':
        return _MaterialExtraMeta(
          code: 'MAT-AL-${mat.id.toString().padLeft(2, '0')}',
          description: 'Cancelería, perfiles y aluminio grueso limpio',
          defaultShrinkagePct: 2.0,
          classificationLabel: 'No Ferroso',
          updatedAt: mat.createdAt,
        );
      case 'bronce':
        return _MaterialExtraMeta(
          code: 'MAT-BR-${mat.id.toString().padLeft(2, '0')}',
          description: 'Piezas fundidas, llaves y viruta limpia',
          defaultShrinkagePct: 1.8,
          classificationLabel: 'No Ferroso',
          updatedAt: mat.createdAt,
        );
      case 'acero':
      default:
        return _MaterialExtraMeta(
          code: 'MAT-FE-${mat.id.toString().padLeft(2, '0')}',
          description: 'Estructuras, láminas viejas y despuntes',
          defaultShrinkagePct: 4.5,
          classificationLabel: 'Ferroso',
          updatedAt: mat.createdAt,
        );
    }
  }

  void _showToast(String message, {bool isError = false}) {
    _toastTimer?.cancel();
    setState(() {
      _toastMessage = message;
      _toastIsError = isError;
    });
    _toastTimer = Timer(const Duration(milliseconds: 2600), () {
      if (mounted) {
        setState(() => _toastMessage = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final materialsAsync = ref.watch(adminMaterialsStreamProvider);
    final purchasesAsync = ref.watch(purchasesListStreamProvider);

    final allMaterials = materialsAsync.valueOrNull ?? const <MaterialsTableData>[];
    final activeMaterials = allMaterials.where((m) => m.isActive).toList();
    final purchases = purchasesAsync.valueOrNull ?? const <PurchaseItem>[];

    // Métricas rápidas
    final int totalActive = activeMaterials.length;
    final copperMat = activeMaterials.where((m) => m.materialType.toLowerCase() == 'cobre').firstOrNull;
    final double refCopperPrice = copperMat?.defaultPricePerUnit ?? 150.00;
    final String refCopperUpdated = copperMat != null
        ? 'Hoy ${DateFormatter.formatTime12h(_resolveMeta(copperMat).updatedAt)}'
        : 'Base SQLite';

    double avgShrinkage = 0.0;
    if (activeMaterials.isNotEmpty) {
      final sum = activeMaterials.fold<double>(
        0.0,
        (acc, m) => acc + _resolveMeta(m).defaultShrinkagePct,
      );
      avgShrinkage = sum / activeMaterials.length;
    }

    // Filtrado por categoría y búsqueda
    final query = _searchQuery.toLowerCase().trim();
    final filteredMaterials = activeMaterials.where((mat) {
      final meta = _resolveMeta(mat);
      final isFerrous = meta.classificationLabel.toLowerCase() == 'ferroso' ||
          mat.materialType.toLowerCase() == 'acero';

      if (_selectedCategoryFilter == 'no-ferroso' && isFerrous) return false;
      if (_selectedCategoryFilter == 'ferroso' && !isFerrous) return false;

      if (query.isEmpty) return true;
      return mat.name.toLowerCase().contains(query) ||
          mat.materialType.toLowerCase().contains(query) ||
          meta.code.toLowerCase().contains(query) ||
          meta.description.toLowerCase().contains(query) ||
          meta.classificationLabel.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.scaffoldBackground, // #FBF9F5
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                // ── TopBar Fija Homologada ───────────────────────────────────
                OperatorHeader(
                  operatorName: 'Alex Harrison',
                  operatorRole: 'Comprador • Caja Principal',
                  onNotificationTap: () => _showToast(
                    '$totalActive materiales activos en catálogo SQLite',
                  ),
                ),

                // ── Contenido Desplazable ────────────────────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 126),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Barra de navegación contextual (< Catálogos | Pill)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.of(context).pop(),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      size: 16,
                                      color: AppColors.brandMuted,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Catálogos',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.brandDarkSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.surfacePure,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AppColors.borderWarm, width: 1),
                                boxShadow: const [AppShadows.soft],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF10B981),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'Catálogo Local',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // 2. Título y botón "+ Nuevo"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Catálogo de Materiales',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brandDarkSurface,
                                      letterSpacing: -0.4,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Gestión de precios, clasificaciones y mermas',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.brandMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: () => _openMaterialFormModal(context),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: AppColors.brandYellow,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.brandYellow.withValues(alpha: 0.50),
                                    width: 1,
                                  ),
                                  boxShadow: const [AppShadows.soft],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(
                                      Icons.add_circle_rounded,
                                      size: 18,
                                      color: AppColors.brandDark,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Nuevo',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.brandDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // 3. Tarjetas de Métricas Rápidas (3 Columnas)
                        Row(
                          children: [
                            Expanded(
                              child: _buildMetricCard(
                                label: 'Total Ítems',
                                valueWidget: Text(
                                  '$totalActive',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brandDarkSurface,
                                  ),
                                ),
                                badgeWidget: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECFDF5),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: const Color(0xFFA7F3D0).withValues(alpha: 0.60),
                                    ),
                                  ),
                                  child: const Text(
                                    'Activos SQLite',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF047857),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildMetricCard(
                                label: 'Cobre 1ra (Ref.)',
                                valueWidget: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: RichText(
                                    text: TextSpan(
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.brandYellowDeep,
                                      ),
                                      children: [
                                        TextSpan(text: NumberFormatter.formatCurrency(refCopperPrice)),
                                        const TextSpan(
                                          text: '/kg',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.brandMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                badgeWidget: Text(
                                  refCopperUpdated,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.brandMuted,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildMetricCard(
                                label: 'Merma Prom.',
                                valueWidget: Text(
                                  '${avgShrinkage.toStringAsFixed(1)}%',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brandDarkSurface,
                                  ),
                                ),
                                badgeWidget: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECFDF5),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: const Color(0xFFA7F3D0).withValues(alpha: 0.60),
                                    ),
                                  ),
                                  child: const Text(
                                    'Tolerancia OK',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF047857),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // 4. Buscador Estilizado
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfacePure,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderWarm, width: 1),
                            boxShadow: const [AppShadows.soft],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (val) => setState(() => _searchQuery = val),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.brandDarkSurface,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                              border: InputBorder.none,
                              hintText: 'Buscar por código, nombre o pureza...',
                              hintStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.brandMuted.withValues(alpha: 0.70),
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                size: 19,
                                color: AppColors.brandMuted,
                              ),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                      icon: const Icon(
                                        Icons.cancel_rounded,
                                        size: 17,
                                        color: AppColors.brandMuted,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // 5. Filter Chips Scrollable
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterChip(
                                keyId: 'all',
                                label: 'Todos ($totalActive)',
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                keyId: 'no-ferroso',
                                label: 'No Ferrosos',
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                keyId: 'ferroso',
                                label: 'Ferrosos',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 6. Tarjetas de Material (CRUD List)
                        if (filteredMaterials.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                            decoration: BoxDecoration(
                              color: AppColors.surfacePure,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.borderWarm),
                            ),
                            child: const Center(
                              child: Text(
                                'No hay materiales que coincidan con el filtro.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.brandMuted,
                                ),
                              ),
                            ),
                          )
                        else
                          ...filteredMaterials.map((mat) {
                            final meta = _resolveMeta(mat);
                            final hasShiftPurchases = purchases.any(
                              (p) => p.materialType.name.toLowerCase() == mat.materialType.toLowerCase(),
                            );

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: MaterialCatalogCard(
                                code: meta.code,
                                name: mat.name,
                                description: meta.description,
                                materialType: mat.materialType,
                                classificationCategory: meta.classificationLabel,
                                pricePerKg: mat.defaultPricePerUnit,
                                defaultShrinkagePct: meta.defaultShrinkagePct,
                                isActive: mat.isActive,
                                updatedLabel: 'Hoy ${DateFormatter.formatTime12h(meta.updatedAt)}',
                                onHistoryTap: () => _openPriceHistorySheet(context, mat, meta),
                                onEditTap: () => _openMaterialFormModal(context, existing: mat),
                                onDeleteTap: () => _handleDeactivateMaterial(
                                  context,
                                  mat,
                                  hasActivePurchases: hasShiftPurchases,
                                ),
                              ),
                            );
                          }),

                        // 7. Callout Informativo (Protección de Compras en Curso)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfacePure,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderWarm, width: 1),
                            boxShadow: const [AppShadows.soft],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.brandYellowLight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.verified_user_rounded,
                                  size: 19,
                                  color: AppColors.brandYellowDeep,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Protección de Compras en Curso',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.brandDarkSurface,
                                      ),
                                    ),
                                    SizedBox(height: 3),
                                    Text(
                                      'Los materiales con pesajes o tickets registrados en caja no pueden eliminarse físicamente para preservar la integridad histórica.',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.brandMuted,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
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
                top: 76,
                left: 24,
                right: 24,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.brandDarkSurface,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [AppShadows.cardDark],
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _toastIsError ? Icons.warning_rounded : Icons.check_circle_rounded,
                        size: 20,
                        color: _toastIsError ? const Color(0xFFF87171) : AppColors.brandYellow,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _toastMessage!,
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

      // ── Cápsula Inferior Flotante Obligatoria (Admin activo = index 1) ──────
      bottomNavigationBar: FloatingAmberBottomNav(
        currentIndex: 1,
        onTabSelected: (index) {
          if (index == 1) {
            Navigator.of(context).popUntil((route) => route.isFirst);
            widget.onNavigateTab?.call(1);
            return;
          }
          Navigator.of(context).popUntil((route) => route.isFirst);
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

  Widget _buildMetricCard({
    required String label,
    required Widget valueWidget,
    required Widget badgeWidget,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.borderWarm.withValues(alpha: 0.70),
          width: 1,
        ),
        boxShadow: const [AppShadows.soft],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppColors.brandMuted,
            ),
          ),
          const SizedBox(height: 6),
          valueWidget,
          const SizedBox(height: 4),
          badgeWidget,
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String keyId,
    required String label,
  }) {
    final isSelected = _selectedCategoryFilter == keyId;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategoryFilter = keyId),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandYellow : AppColors.surfacePure,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? AppColors.brandYellow : AppColors.borderWarm,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? AppColors.brandDarkSurface : AppColors.brandMuted,
          ),
        ),
      ),
    );
  }

  Future<String> _generateNextUniqueSku(AppDatabase db) async {
    final rows = await db.select(db.catalogMaterials).get();
    final usedCodes = <String>{
      for (final r in rows)
        if (r.code != null && r.code!.trim().isNotEmpty)
          r.code!.trim().toUpperCase(),
      for (final m in _extraMetaMap.values)
        if (m.code.trim().isNotEmpty) m.code.trim().toUpperCase(),
    };
    var seq = 1;
    while (true) {
      final candidate = 'MAT-${seq.toString().padLeft(3, '0')}';
      if (!usedCodes.contains(candidate)) return candidate;
      seq++;
    }
  }

  // ── Modal Bottom Sheet: Alta / Edición de Material (Kinetic Amber MVP) ────
  Future<void> _openMaterialFormModal(
    BuildContext context, {
    MaterialsTableData? existing,
  }) async {
    final db = ref.read(databaseProvider);
    final isEdit = existing != null;
    final meta = isEdit ? _resolveMeta(existing) : null;
    final suggestedNewCode = await _generateNextUniqueSku(db);
    if (!context.mounted) return;

    MaterialFormModal.show(
      context,
      isEdit: isEdit,
      initialCode: meta?.code ?? suggestedNewCode,
      suggestedNewCode: suggestedNewCode,
      initialName: existing?.name ?? '',
      initialDescription: meta?.description ?? '',
      initialMaterialType: existing?.materialType ?? 'cobre',
      initialClassificationLabel: meta?.classificationLabel ?? 'No Ferroso',
      initialPricePerKg: existing?.defaultPricePerUnit ?? 0.0,
      initialSalePricePerKg: (meta?.salePricePerKgCents ?? 0) / 100.0,
      initialShrinkagePct: meta?.defaultShrinkagePct ?? 1.5,
      initialIsActive: existing?.isActive ?? true,
      onSave: (result) async {
        final existingUuid = (!result.isNewRecord && existing != null)
            ? _catalogUuidByLegacyId[existing.id]
            : null;
        final trimmedCode = result.code.trim().toUpperCase();
        final resolvedCode = trimmedCode.isNotEmpty
            ? trimmedCode
            : await _generateNextUniqueSku(db);

        // Validar unicidad de SKU antes de insertar para dar un mensaje claro
        final allCatalog = await db.select(db.catalogMaterials).get();
        for (final row in allCatalog) {
          final rowCode = (row.code ?? '').trim().toUpperCase();
          if (rowCode == resolvedCode && row.id != existingUuid) {
            throw FormatException(
              'El código SKU "$resolvedCode" ya está asignado a "${row.name}".',
            );
          }
        }

        // Transacción atómica: `materials_table` y `materials` nunca quedan desincronizadas
        await db.transaction(() async {
          int materialId;

          if (!result.isNewRecord && existing != null) {
            materialId = existing.id;
            await (db.update(db.materialsTable)
                  ..where((t) => t.id.equals(existing.id)))
                .write(
              MaterialsTableCompanion(
                name: Value(result.name),
                materialType: Value(result.materialType),
                defaultPricePerUnit: Value(result.pricePerKg),
                isActive: Value(result.isActive),
              ),
            );
          } else {
            materialId = await db.into(db.materialsTable).insert(
                  MaterialsTableCompanion.insert(
                    name: result.name,
                    materialType: result.materialType,
                    defaultUnit: const Value('kg'),
                    defaultPricePerUnit: Value(result.pricePerKg),
                    isActive: Value(result.isActive),
                  ),
                );
          }

          await _saveExtraMetadata(
            materialId,
            _MaterialExtraMeta(
              code: resolvedCode,
              description: result.description.isEmpty
                  ? 'Material reciclable estándar'
                  : result.description,
              defaultShrinkagePct: result.defaultShrinkagePct,
              salePricePerKgCents: (result.salePricePerKg * 100).round(),
              classificationLabel: result.classificationLabel,
              updatedAt: DateTime.now(),
            ),
            isNewRecord: result.isNewRecord,
            pricePerKg: result.pricePerKg,
            isActive: result.isActive,
          );
        });

        if (!mounted) return;
        _showToast(
          result.isNewRecord
              ? 'Material registrado: ${result.name}'
              : 'Material actualizado: ${result.name}',
        );
      },
    );
  }

  // ── Desactivación Lógica (`is_active = 0`) con Protección de Turno ────────
  void _handleDeactivateMaterial(
    BuildContext context,
    MaterialsTableData mat, {
    required bool hasActivePurchases,
  }) {
    if (hasActivePurchases) {
      _showToast(
        'Bloqueado: ${mat.name} tiene compras registradas en caja.',
        isError: true,
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surfacePure,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '¿Desactivar material?',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.brandDarkSurface,
          ),
        ),
        content: Text(
          'Se desactivará "${mat.name}" del catálogo activo (borrado lógico sin alterar historial).',
          style: const TextStyle(fontSize: 13, color: AppColors.brandMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancelar', style: TextStyle(color: AppColors.brandMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final db = ref.read(databaseProvider);
              await (db.update(db.materialsTable)..where((t) => t.id.equals(mat.id)))
                  .write(const MaterialsTableCompanion(isActive: Value(false)));
              final catalogUuid = _catalogUuidByLegacyId[mat.id];
              if (catalogUuid != null) {
                await ref
                    .read(catalogsRepositoryProvider)
                    .setCatalogMaterialActive(catalogUuid, false);
              }
              if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
              _showToast('${mat.name} desactivado del catálogo.');
            },
            child: const Text('Desactivar'),
          ),
        ],
      ),
    );
  }

  // ── Hoja de Historial de Precios ───────────────────────────────────────────
  void _openPriceHistorySheet(
    BuildContext context,
    MaterialsTableData mat,
    _MaterialExtraMeta meta,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfacePure,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Historial de Precios • ${meta.code}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandDarkSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                mat.name,
                style: const TextStyle(fontSize: 12.5, color: AppColors.brandMuted),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWarm,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderWarm),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tarifa Vigente Actual',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Actualizado: ${DateFormatter.formatDate(meta.updatedAt)} ${DateFormatter.formatTime12h(meta.updatedAt)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.brandMuted,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${NumberFormatter.formatCurrency(mat.defaultPricePerUnit)}/kg',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandDarkSurface,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Nota MVP: Los cambios futuros de tarifa no alteran los tickets de compra ya pagados (fotografía histórica inmutable).',
                style: TextStyle(fontSize: 11, color: AppColors.brandMuted),
              ),
            ],
          ),
        );
      },
    );
  }
}
