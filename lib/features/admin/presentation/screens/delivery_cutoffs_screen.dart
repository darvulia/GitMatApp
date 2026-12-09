import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/floating_nav_bar.dart';
import '../../../dashboard/presentation/widgets/operator_header.dart';
import '../../../purchases/domain/entities/purchase_item.dart';
import '../../../purchases/presentation/providers/purchases_provider.dart';
import '../../../purchases/presentation/screens/new_purchase_screen.dart';
import '../../domain/entities/delivery_cutoff.dart';
import '../widgets/delivery_cutoff_card.dart';
import '../widgets/delivery_manifest_modal.dart';
import '../widgets/new_delivery_cutoff_modal.dart';

enum _CutoffFilterTab { all, confirmed, draft, cancelled }

/// Pantalla de gestión de Cortes de Entrega a Fundición (`delivery_cutoffs` + `delivery_packages` MVP v1.0).
/// 100% Offline-First, precisión entera (gramos/centavos), 0% merma en paquetes limpios y manifiesto sin QR.
class DeliveryCutoffsScreen extends ConsumerStatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const DeliveryCutoffsScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  ConsumerState<DeliveryCutoffsScreen> createState() =>
      _DeliveryCutoffsScreenState();
}

class _DeliveryCutoffsScreenState extends ConsumerState<DeliveryCutoffsScreen> {
  static const String _cutoffsStorageKey = 'mvp_delivery_cutoffs_v1';
  static const String _buyersStorageKey = 'mvp_catalog_buyers_v1';

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  _CutoffFilterTab _activeFilter = _CutoffFilterTab.all;

  List<DeliveryCutoffRecord> _cutoffs = const [];
  List<String> _buyerSuggestions = const [];
  String? _toastMessage;
  Timer? _toastTimer;

  static const List<DeliveryMaterialOption> _defaultMaterialOptions = [
    DeliveryMaterialOption(
      id: 'cobre',
      name: 'Cobre de 1ra',
      symbol: 'Cu',
      classification: 'Grado A 99.9%',
      pricePerKgCents: 17000,
    ),
    DeliveryMaterialOption(
      id: 'aluminio',
      name: 'Aluminio Perfil',
      symbol: 'Al',
      classification: '6063 T5',
      pricePerKgCents: 5000,
    ),
    DeliveryMaterialOption(
      id: 'bronce',
      name: 'Bronce Pesado',
      symbol: 'Bz',
      classification: 'SAE 660',
      pricePerKgCents: 13000,
    ),
    DeliveryMaterialOption(
      id: 'acero',
      name: 'Acero Inox 304',
      symbol: 'SS',
      classification: 'Limpio',
      pricePerKgCents: 2861,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadLocalData();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCutoffs = prefs.getString(_cutoffsStorageKey);
    final savedBuyers = prefs.getString(_buyersStorageKey);

    List<DeliveryCutoffRecord> loadedCutoffs;
    if (savedCutoffs != null && savedCutoffs.isNotEmpty) {
      final decoded = jsonDecode(savedCutoffs) as List<dynamic>;
      loadedCutoffs = decoded
          .map((e) => DeliveryCutoffRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      final now = DateTime.now();
      loadedCutoffs = _buildInitialSeedCutoffs(now);
      await prefs.setString(
        _cutoffsStorageKey,
        jsonEncode(loadedCutoffs.map((e) => e.toJson()).toList()),
      );
    }

    final buyers = <String>[];
    if (savedBuyers != null && savedBuyers.isNotEmpty) {
      try {
        final decoded = jsonDecode(savedBuyers) as List<dynamic>;
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            final name = (item['name'] as String?)?.trim() ?? '';
            final isActive = item['isActive'] as bool? ?? true;
            if (isActive && name.isNotEmpty) {
              buyers.add(name);
            }
          }
        }
      } catch (_) {}
    }
    if (buyers.isEmpty) {
      buyers.addAll(const [
        'Fundidora Metales del Norte S.A.',
        'Fundición Industrial del Norte',
        'Siderúrgica Metálica Central',
      ]);
    }

    if (!mounted) return;
    setState(() {
      _cutoffs = loadedCutoffs;
      _buyerSuggestions = buyers;
    });
  }

  List<DeliveryCutoffRecord> _buildInitialSeedCutoffs(DateTime now) {
    final todayMorning = DateTime(now.year, now.month, now.day, 10, 15);
    return [
      DeliveryCutoffRecord(
        id: 'ent-seed-89',
        folio: DeliveryCutoffDomain.generateFolio(todayMorning, 89),
        buyerId: 'buy-1',
        buyerName: 'Fundidora Metales del Norte S.A.',
        destinationName: 'Fundidora Metales del Norte S.A.',
        deliveryDate: todayMorning,
        status: DeliveryCutoffStatus.confirmed,
        notes: 'Rabón #04 • Operador Roberto Garza',
        createdAt: todayMorning,
        confirmedAt: todayMorning,
        packages: [
          DeliveryPackageRecord(
            id: 'pkg-seed-1',
            materialId: 'cobre',
            materialName: 'Cobre de 1ra',
            materialSymbol: 'Cu',
            classificationLabel: 'Grado A 99.9%',
            packageType: DeliveryPackageType.bale,
            packageCount: 3,
            netWeightGrams: 1850000, // 1,850 kg
            shrinkagePctBasisPoints: 0,
            referencePricePerKgCents: 17000, // $170.00/kg = $314,500.00
            notes: 'Brillante / Desnudo • sellados',
            createdAt: todayMorning,
          ),
          DeliveryPackageRecord(
            id: 'pkg-seed-2',
            materialId: 'aluminio',
            materialName: 'Aluminio Perfil',
            materialSymbol: 'Al',
            classificationLabel: '6063 T5',
            packageType: DeliveryPackageType.bale,
            packageCount: 8,
            netWeightGrams: 2400000, // 2,400 kg
            shrinkagePctBasisPoints: 0,
            referencePricePerKgCents: 5000, // $50.00/kg = $120,000.00
            notes: 'Sin impurezas',
            createdAt: todayMorning,
          ),
          DeliveryPackageRecord(
            id: 'pkg-seed-3',
            materialId: 'bronce',
            materialName: 'Bronce Pesado',
            materialSymbol: 'Bz',
            classificationLabel: 'SAE 660',
            packageType: DeliveryPackageType.drum,
            packageCount: 2,
            netWeightGrams: 920000, // 920 kg
            shrinkagePctBasisPoints: 0,
            referencePricePerKgCents: 13000, // $130.00/kg = $119,600.00
            notes: 'Bronce Rojo',
            createdAt: todayMorning,
          ),
          DeliveryPackageRecord(
            id: 'pkg-seed-4',
            materialId: 'acero',
            materialName: 'Acero Inox 304',
            materialSymbol: 'SS',
            classificationLabel: 'Alimenticio',
            packageType: DeliveryPackageType.cube,
            packageCount: 4,
            netWeightGrams: 3100000, // 3,100 kg
            shrinkagePctBasisPoints: 0,
            referencePricePerKgCents: 2861, // $28.61/kg = $88,691.00
            notes: 'Grado limpio • compactos',
            createdAt: todayMorning,
          ),
        ],
      ),
    ];
  }

  Future<void> _saveCutoffs(List<DeliveryCutoffRecord> updated) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _cutoffsStorageKey,
      jsonEncode(updated.map((e) => e.toJson()).toList()),
    );
    if (!mounted) return;
    setState(() => _cutoffs = updated);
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

  Map<String, int> _computeCurrentStockByMaterialGrams(
    List<PurchaseItem> purchases, {
    String? excludeCutoffId,
  }) {
    final stock = <String, int>{
      'cobre': 0,
      'aluminio': 0,
      'bronce': 0,
      'acero': 0,
    };

    for (final purchase in purchases) {
      final key = purchase.materialType.name.toLowerCase();
      stock[key] = (stock[key] ?? 0) + (purchase.netQuantity * 1000).round();
    }

    for (final cutoff in _cutoffs) {
      if (cutoff.id == excludeCutoffId) continue;
      if (cutoff.status == DeliveryCutoffStatus.confirmed) {
        for (final pkg in cutoff.packages) {
          stock[pkg.materialId] =
              (stock[pkg.materialId] ?? 0) - pkg.netWeightGrams;
        }
      }
    }
    return stock;
  }

  Future<void> _openEditCutoffModal(
    DeliveryCutoffRecord cutoff,
    List<PurchaseItem> purchases,
  ) async {
    final stockWithoutCurrent = _computeCurrentStockByMaterialGrams(
      purchases,
      excludeCutoffId: cutoff.id,
    );
    final result = await showModalBottomSheet<NewDeliveryCutoffResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NewDeliveryCutoffModal(
        materials: _defaultMaterialOptions,
        buyerSuggestions: _buyerSuggestions,
        currentStockByMaterialGrams: stockWithoutCurrent,
        folioPreview: cutoff.folio,
        initialCutoff: cutoff,
      ),
    );

    if (result == null) return;

    final now = DateTime.now();
    final updatedStatus = result.confirmImmediately
        ? DeliveryCutoffStatus.confirmed
        : DeliveryCutoffStatus.draft;
    final updatedCutoff = cutoff.copyWith(
      destinationName: result.destinationName,
      buyerName: result.buyerName,
      deliveryDate: result.deliveryDate,
      notes: result.notes,
      packages: result.packages,
      status: updatedStatus,
      confirmedAt: updatedStatus == DeliveryCutoffStatus.confirmed
          ? (cutoff.confirmedAt ?? now)
          : cutoff.confirmedAt,
    );

    final updatedList = _cutoffs
        .map((item) => item.id == cutoff.id ? updatedCutoff : item)
        .toList();
    await _saveCutoffs(updatedList);
    _showToast('Corte ${cutoff.folio} actualizado con éxito');
    if (result.openManifestOnSave && mounted) {
      _openManifestPreview(updatedCutoff);
    }
  }

  Future<void> _openNewCutoffModal(List<PurchaseItem> purchases) async {
    final now = DateTime.now();
    final nextSequence = _cutoffs.length + 89;
    final previewFolio = DeliveryCutoffDomain.generateFolio(now, nextSequence);
    final currentStock = _computeCurrentStockByMaterialGrams(purchases);
    final result = await showModalBottomSheet<NewDeliveryCutoffResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NewDeliveryCutoffModal(
        materials: _defaultMaterialOptions,
        buyerSuggestions: _buyerSuggestions,
        currentStockByMaterialGrams: currentStock,
        folioPreview: previewFolio,
      ),
    );

    if (result == null) return;

    final createdNow = DateTime.now();
    final folio = DeliveryCutoffDomain.generateFolio(
      result.deliveryDate,
      nextSequence,
    );
    final newCutoff = DeliveryCutoffRecord(
      id: 'ent-${createdNow.microsecondsSinceEpoch}',
      folio: folio,
      buyerName: result.buyerName,
      destinationName: result.destinationName,
      deliveryDate: result.deliveryDate,
      status: result.confirmImmediately
          ? DeliveryCutoffStatus.confirmed
          : DeliveryCutoffStatus.draft,
      notes: result.notes,
      packages: result.packages,
      createdAt: createdNow,
      confirmedAt: result.confirmImmediately ? createdNow : null,
    );

    await _saveCutoffs([newCutoff, ..._cutoffs]);
    _showToast(
      result.confirmImmediately
          ? 'Corte $folio confirmado (salida DELIVERY_OUT registrada)'
          : 'Borrador $folio guardado localmente',
    );
    if (result.openManifestOnSave && mounted) {
      _openManifestPreview(newCutoff);
    }
  }

  Future<void> _confirmDraftCutoff(
    DeliveryCutoffRecord cutoff,
    List<PurchaseItem> purchases,
  ) async {
    final currentStock = _computeCurrentStockByMaterialGrams(purchases);
    final shortages = DeliveryCutoffDomain.evaluateInventoryShortages(
      currentStockByMaterialGrams: currentStock,
      packages: cutoff.packages,
    );

    if (shortages.isNotEmpty) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.surfacePure,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFD97706),
                size: 24,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Advertencia de Inventario',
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
              const Text(
                'Confirmar este corte dejará existencia negativa en:',
                style: TextStyle(fontSize: 12.5, color: AppColors.brandMuted),
              ),
              const SizedBox(height: 10),
              ...shortages.map(
                (w) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '• ${w.materialName}: actual ${NumberFormatter.formatNumber(w.currentStockGrams / 1000.0)} kg → saldo ${NumberFormatter.formatNumber(w.resultingBalanceGrams / 1000.0)} kg',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.error,
                    ),
                  ),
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
              child: const Text('Continuar y Confirmar'),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }

    final updated = _cutoffs
        .map(
          (item) => item.id == cutoff.id
              ? item.copyWith(
                  status: DeliveryCutoffStatus.confirmed,
                  confirmedAt: DateTime.now(),
                )
              : item,
        )
        .toList();
    await _saveCutoffs(updated);
    _showToast('Corte ${cutoff.folio} confirmado con éxito');
  }

  Future<void> _cancelCutoff(DeliveryCutoffRecord cutoff) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfacePure,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Cancelar Corte de Entrega',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.brandDarkSurface,
          ),
        ),
        content: Text(
          'El corte ${cutoff.folio} pasará a estado Cancelado (sin borrado físico) y se revertirá su salida de inventario si estaba confirmado.',
          style: const TextStyle(fontSize: 12.5, color: AppColors.brandMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Mantener'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Cancelar Corte'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    final updated = _cutoffs
        .map(
          (item) => item.id == cutoff.id
              ? item.copyWith(status: DeliveryCutoffStatus.cancelled)
              : item,
        )
        .toList();
    await _saveCutoffs(updated);
    _showToast('Corte ${cutoff.folio} marcado como cancelado');
  }

  void _openManifestPreview(DeliveryCutoffRecord cutoff) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DeliveryManifestModal(
        cutoff: cutoff,
        onExport: () => _exportManifestLocally(cutoff),
      ),
    );
  }

  /// Exporta manifiesto imprimible local en HTML **sin código QR** (100% offline).
  Future<void> _exportManifestLocally(DeliveryCutoffRecord cutoff) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final manifestsDir = Directory(p.join(docsDir.path, 'manifests'));
    if (!manifestsDir.existsSync()) {
      await manifestsDir.create(recursive: true);
    }

    final rowsHtml = cutoff.packages.asMap().entries.map((entry) {
      final idx = entry.key + 1;
      final pkg = entry.value;
      return '<tr>'
          '<td>$idx</td>'
          '<td>${pkg.materialName} (${pkg.classificationLabel})</td>'
          '<td>${pkg.packageCount} ${pkg.packageType.displayName}</td>'
          '<td>0%</td>'
          '<td style="text-align:right">${NumberFormatter.formatNumber(pkg.netWeightKg)} kg</td>'
          '</tr>';
    }).join('\n');

    final htmlContent = '''<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="utf-8" />
  <title>Manifiesto ${cutoff.folio}</title>
  <style>
    body { font-family: sans-serif; color: #141E38; padding: 24px; }
    h1 { margin: 0 0 4px 0; }
    table { width: 100%; border-collapse: collapse; margin-top: 16px; }
    th, td { border: 1px solid #EFE9DC; padding: 8px; font-size: 13px; text-align: left; }
    th { background: #FFF8ED; }
  </style>
</head>
<body>
  <h1>Manifiesto de Entrega — ${cutoff.folio}</h1>
  <p><strong>Destino:</strong> ${cutoff.destinationName}<br/>
     <strong>Fecha:</strong> ${DateFormatter.formatDate(cutoff.deliveryDate)} ${DateFormatter.formatTime12h(cutoff.deliveryDate)}<br/>
     <strong>Estado:</strong> ${cutoff.status.displayName} • <strong>Merma:</strong> 0% (Paquetes limpios • Sin QR)</p>
  <table>
    <thead>
      <tr><th>#</th><th>Material</th><th>Empaque</th><th>Merma</th><th>Peso Neto</th></tr>
    </thead>
    <tbody>
      $rowsHtml
    </tbody>
  </table>
  <p><strong>Total Empaques:</strong> ${cutoff.totalPackageUnits} uds &nbsp;|&nbsp;
     <strong>Peso Neto Limpio:</strong> ${NumberFormatter.formatNumber(cutoff.totalNetWeightGrams / 1000.0)} kg &nbsp;|&nbsp;
     <strong>Valor Ref.:</strong> ${NumberFormatter.formatCurrency(cutoff.totalEstimatedValueCents / 100.0)}</p>
</body>
</html>''';

    final filePath = p.join(manifestsDir.path, '${cutoff.folio}.html');
    await File(filePath).writeAsString(htmlContent);
    _showToast('Manifiesto ${cutoff.folio} exportado localmente (sin QR)');
  }

  @override
  Widget build(BuildContext context) {
    final purchasesAsync = ref.watch(purchasesListStreamProvider);
    final purchases = purchasesAsync.valueOrNull ?? const <PurchaseItem>[];

    final activeCutoffs = _cutoffs
        .where((c) => c.status != DeliveryCutoffStatus.cancelled)
        .toList();
    final confirmedCount = _cutoffs
        .where((c) => c.status == DeliveryCutoffStatus.confirmed)
        .length;
    final draftCount =
        _cutoffs.where((c) => c.status == DeliveryCutoffStatus.draft).length;
    final cancelledCount = _cutoffs
        .where((c) => c.status == DeliveryCutoffStatus.cancelled)
        .length;

    final int totalCleanGrams = activeCutoffs.fold<int>(
      0,
      (sum, c) => sum + c.totalNetWeightGrams,
    );
    final int totalPackageUnits = activeCutoffs.fold<int>(
      0,
      (sum, c) => sum + c.totalPackageUnits,
    );
    final int totalValueCents = activeCutoffs.fold<int>(
      0,
      (sum, c) => sum + c.totalEstimatedValueCents,
    );
    final distinctMetals = <String>{
      for (final c in activeCutoffs)
        for (final p in c.packages) p.materialId,
    };

    final query = _searchQuery.toLowerCase().trim();
    final filteredCutoffs = _cutoffs.where((c) {
      final matchesTab = switch (_activeFilter) {
        _CutoffFilterTab.all => true,
        _CutoffFilterTab.confirmed => c.status == DeliveryCutoffStatus.confirmed,
        _CutoffFilterTab.draft => c.status == DeliveryCutoffStatus.draft,
        _CutoffFilterTab.cancelled => c.status == DeliveryCutoffStatus.cancelled,
      };
      if (!matchesTab) return false;
      if (query.isEmpty) return true;
      final inHeader = c.folio.toLowerCase().contains(query) ||
          c.destinationName.toLowerCase().contains(query) ||
          (c.buyerName?.toLowerCase().contains(query) ?? false) ||
          c.notes.toLowerCase().contains(query);
      final inPackages = c.packages.any(
        (pkg) =>
            pkg.materialName.toLowerCase().contains(query) ||
            pkg.packageType.displayName.toLowerCase().contains(query) ||
            pkg.classificationLabel.toLowerCase().contains(query),
      );
      return inHeader || inPackages;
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
                    '${activeCutoffs.length} cortes activos • 0% merma en entregas',
                  ),
                ),

                // ── Barra Contextual (← Admin + Lotes Limpios 0% Merma) ────
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBackground,
                    border: Border(
                      bottom: BorderSide(
                        color: AppColors.borderWarm.withValues(alpha: 0.7),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfacePure,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.borderWarm,
                              width: 1,
                            ),
                            boxShadow: const [AppShadows.soft],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.arrow_back_rounded,
                                size: 15,
                                color: AppColors.brandDarkSurface,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Admin',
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
                      const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F8F2),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: const Color(0xFFC2EED9),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Flexible(
                                child: Text(
                                  'Lotes Limpios (0% Merma)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0A6C45),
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

                // ── Contenido Principal Desplazable ─────────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 126),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Titular & Botón + Nuevo Corte
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Cortes de Entrega',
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
                                    'Despacho a fundición • Pesaje y manifiesto limpio',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.brandMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.brandYellow,
                                foregroundColor: AppColors.brandDarkSurface,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: () => _openNewCutoffModal(purchases),
                              icon: const Icon(Icons.add_rounded, size: 17),
                              label: const Text(
                                'Nuevo Corte',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // 2. Tarjetas Métricas (3 KPIs)
                        Row(
                          children: [
                            Expanded(
                              child: _buildKpiCard(
                                label: 'Total Limpio',
                                icon: Icons.scale_rounded,
                                iconColor: AppColors.brandYellow,
                                primaryValue:
                                    '${NumberFormatter.formatNumber(totalCleanGrams / 1000.0)} kg',
                                badgeText: '0% merma',
                                badgeBg: const Color(0xFFECFDF5),
                                badgeTextColor: const Color(0xFF047857),
                                badgeBorderColor: const Color(0xFFD1FAE5),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildKpiCard(
                                label: 'Paquetes',
                                icon: Icons.inventory_2_rounded,
                                iconColor: AppColors.brandDarkSurface,
                                primaryValue: '$totalPackageUnits uds',
                                badgeText:
                                    '${distinctMetals.length} ${distinctMetals.length == 1 ? 'Metal' : 'Metales'}',
                                badgeBg: AppColors.scaffoldBackground,
                                badgeTextColor: AppColors.brandMuted,
                                badgeBorderColor: AppColors.borderWarm,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildKpiCard(
                                label: 'Valor Neto',
                                icon: Icons.payments_rounded,
                                iconColor: const Color(0xFF059669),
                                primaryValue: _formatCompactCurrency(
                                  totalValueCents,
                                ),
                                badgeText: 'MXN Neto',
                                badgeBg: const Color(0xFFFFF8ED),
                                badgeTextColor: AppColors.brandYellowDeep,
                                badgeBorderColor: AppColors.brandYellow
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // 3. Buscador
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfacePure,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.borderWarm,
                              width: 1,
                            ),
                            boxShadow: const [AppShadows.soft],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => setState(() => _searchQuery = v),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.brandDarkSurface,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              border: InputBorder.none,
                              hintText:
                                  'Buscar corte, folio ENT, destino o metal...',
                              hintStyle: const TextStyle(
                                fontSize: 12,
                                color: AppColors.brandMuted,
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
                                        Icons.close_rounded,
                                        size: 17,
                                        color: AppColors.brandMuted,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // 4. Chips de Filtro por Estado MVP (`DRAFT`, `CONFIRMED`, `CANCELLED`)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterChip(
                                label: 'Todos (${_cutoffs.length})',
                                selected: _activeFilter == _CutoffFilterTab.all,
                                onTap: () => setState(
                                  () => _activeFilter = _CutoffFilterTab.all,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                label: 'Confirmados ($confirmedCount)',
                                selected:
                                    _activeFilter == _CutoffFilterTab.confirmed,
                                onTap: () => setState(
                                  () => _activeFilter =
                                      _CutoffFilterTab.confirmed,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                label: 'Borradores ($draftCount)',
                                selected:
                                    _activeFilter == _CutoffFilterTab.draft,
                                onTap: () => setState(
                                  () => _activeFilter = _CutoffFilterTab.draft,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                label: 'Cancelados ($cancelledCount)',
                                selected:
                                    _activeFilter == _CutoffFilterTab.cancelled,
                                onTap: () => setState(
                                  () => _activeFilter =
                                      _CutoffFilterTab.cancelled,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 5. Listado de Fichas de Cortes de Entrega
                        if (filteredCutoffs.isEmpty)
                          _buildEmptyState()
                        else
                          ...filteredCutoffs.map(
                            (cutoff) => Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: DeliveryCutoffCard(
                                cutoff: cutoff,
                                onViewManifest: () =>
                                    _openManifestPreview(cutoff),
                                onExportManifest: () =>
                                    _exportManifestLocally(cutoff),
                                onConfirmDraft:
                                    cutoff.status == DeliveryCutoffStatus.draft
                                        ? () => _confirmDraftCutoff(
                                              cutoff,
                                              purchases,
                                            )
                                        : null,
                                onEditCutoff: cutoff.status !=
                                        DeliveryCutoffStatus.cancelled
                                    ? () => _openEditCutoffModal(
                                          cutoff,
                                          purchases,
                                        )
                                    : null,
                                onCancelCutoff: cutoff.status !=
                                        DeliveryCutoffStatus.cancelled
                                    ? () => _cancelCutoff(cutoff)
                                    : null,
                              ),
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
    required IconData icon,
    required Color iconColor,
    required String primaryValue,
    required String badgeText,
    required Color badgeBg,
    required Color badgeTextColor,
    required Color badgeBorderColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderWarm, width: 1),
        boxShadow: const [AppShadows.soft],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandMuted,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(icon, size: 15, color: iconColor),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              primaryValue,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.brandDarkSurface,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: badgeBorderColor, width: 1),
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

  Widget _buildFilterChip({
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
            width: 1,
          ),
          boxShadow: const [AppShadows.soft],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color:
                selected ? AppColors.brandDarkSurface : AppColors.brandMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderWarm, width: 1),
        boxShadow: const [AppShadows.soft],
      ),
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: AppColors.brandYellowLight,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.local_shipping_outlined,
                size: 24,
                color: AppColors.brandYellowDeep,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'No hay cortes de entrega',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.brandDarkSurface,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Crea un nuevo corte para agrupar paquetes limpios (0% merma) y generar su manifiesto.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.brandMuted),
          ),
        ],
      ),
    );
  }

  String _formatCompactCurrency(int cents) {
    final mxn = cents / 100.0;
    if (mxn >= 1000000) {
      return '\$${(mxn / 1000000).toStringAsFixed(2)}M';
    }
    if (mxn >= 1000) {
      return '\$${(mxn / 1000).toStringAsFixed(1)}k';
    }
    return NumberFormatter.formatCurrency(mxn);
  }
}
