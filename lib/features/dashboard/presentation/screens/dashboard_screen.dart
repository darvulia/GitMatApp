import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/material_types.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../purchases/domain/entities/purchase_item.dart';
import '../../../purchases/presentation/providers/purchases_provider.dart';
import '../../../purchases/presentation/screens/new_purchase_screen.dart';
import '../../../purchases/presentation/screens/purchases_history_screen.dart';
import '../widgets/active_batch_card.dart';
import '../widgets/cash_fund_card.dart';
import '../widgets/kpi_metrics_grid.dart';
import '../widgets/materials_breakdown_section.dart';
import '../widgets/new_purchase_cta_card.dart';
import '../widgets/operator_header.dart';
import '../widgets/period_selector_pills.dart';
import '../widgets/recent_weighings_section.dart';

/// Proveedor reactivo de precios base por kg en centavos desde el catálogo SQLite (`materials`)
final catalogPricesCentsProvider = StreamProvider.autoDispose<Map<MetalType, int>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.materialsTable).watch().map((rows) {
    final map = <MetalType, int>{
      MetalType.cobre: 14500,
      MetalType.bronce: 10500,
      MetalType.aluminio: 3500,
      MetalType.acero: 700,
    };
    for (final row in rows) {
      if (!row.isActive) continue;
      final normalized = row.materialType.toLowerCase();
      MetalType? type;
      for (final candidate in MetalType.values) {
        if (candidate.name == normalized || candidate.key == normalized) {
          type = candidate;
          break;
        }
      }
      if (type != null) {
        map[type] = (row.defaultPricePerUnit * 100).round();
      }
    }
    return map;
  });
});

class DashboardScreen extends ConsumerStatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const DashboardScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  // Saldo inicial de la caja única en centavos ($50,000.00 MXN = 5,000,000 centavos)
  static const int _defaultOpeningBalanceCents = 5000000;
  static const int _targetCutoffCapacityGrams = 8340000; // ~8,340 kg capacidad de corte a fundición

  int _selectedPeriodIndex = 0; // 0: Hoy (Diario), 1: Mes, 2: Corte #C-085

  List<PurchaseItem> _filterPurchasesByPeriod(List<PurchaseItem> all, int periodIndex) {
    if (all.isEmpty) return const [];
    final now = DateTime.now();
    if (periodIndex == 0) {
      return all.where((p) =>
          p.purchaseDate.year == now.year &&
          p.purchaseDate.month == now.month &&
          p.purchaseDate.day == now.day).toList();
    } else if (periodIndex == 1) {
      return all.where((p) =>
          p.purchaseDate.year == now.year &&
          p.purchaseDate.month == now.month).toList();
    }
    // periodIndex == 2 -> Corte activo (todas las compras acumuladas en acopio)
    return all;
  }

  @override
  Widget build(BuildContext context) {
    final purchasesAsync = ref.watch(purchasesListStreamProvider);
    final pricesAsync = ref.watch(catalogPricesCentsProvider);

    final allPurchases = purchasesAsync.valueOrNull ?? const <PurchaseItem>[];
    final filteredPurchases = _filterPurchasesByPeriod(allPurchases, _selectedPeriodIndex);
    final hasAnyDbPurchases = allPurchases.isNotEmpty;

    // Cálculos exactos en enteros (centavos y gramos) según regla MVP `rounding = none`
    final int allOutflowsCents = allPurchases.fold<int>(
      0,
      (sum, item) => sum + (item.totalCost * 100).round(),
    );
    final int allNetGrams = allPurchases.fold<int>(
      0,
      (sum, item) => sum + (item.netQuantity * 1000).round(),
    );

    // Saldo esperado en caja única = saldo_inicial + ingresos - egresos
    final int availableCashCents = hasAnyDbPurchases
        ? (_defaultOpeningBalanceCents - allOutflowsCents)
        : 3285000; // $32,850.00 MXN referencia visual inicial

    // Métricas KPI del período seleccionado
    final int periodSpentCents = hasAnyDbPurchases
        ? filteredPurchases.fold<int>(0, (s, p) => s + (p.totalCost * 100).round())
        : 1842000;
    final int periodNetGrams = hasAnyDbPurchases
        ? filteredPurchases.fold<int>(0, (s, p) => s + (p.netQuantity * 1000).round())
        : 4120000;
    final int periodWasteGrams = hasAnyDbPurchases
        ? filteredPurchases.fold<int>(0, (s, p) => s + (p.wasteQuantity * 1000).round())
        : 118600; // ~2.8% de merma en referencia
    final int periodWeighings = hasAnyDbPurchases ? filteredPurchases.length : 26;

    // Acopio activo hacia fundición (Corte #C-085)
    final int batchAccumulatedCents = hasAnyDbPurchases ? allOutflowsCents : 4291000;
    final int batchClassifiedGrams = hasAnyDbPurchases ? allNetGrams : 6840000;
    final int batchPercent = hasAnyDbPurchases
        ? ((batchClassifiedGrams / _targetCutoffCapacityGrams) * 100).round().clamp(1, 100)
        : 82;

    final currentMonthName = DateFormatter.monthName(DateTime.now().month);
    final pricesMap = pricesAsync.valueOrNull ??
        const <MetalType, int>{
          MetalType.cobre: 14500,
          MetalType.bronce: 10500,
          MetalType.aluminio: 3500,
          MetalType.acero: 700,
        };

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground, // #FBF9F5 exacto del HTML
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── TopBar fija con borde inferior #EFE9DC/70 como en el HTML ────
            OperatorHeader(
              operatorName: 'Alex Harrison',
              operatorRole: 'Comprador • Caja Principal',
              onNotificationTap: () => _showDaySummaryModal(
                context,
                totalSpentCents: periodSpentCents,
                totalNetGrams: periodNetGrams,
                totalWasteGrams: periodWasteGrams,
                totalCount: periodWeighings,
              ),
            ),

            // ── Contenido desplazable principal (px-5 pt-2.5 pb-28 space-y-3.5)
            Expanded(
              child: RefreshIndicator(
                color: AppColors.brandDarkSurface,
                backgroundColor: AppColors.brandYellow,
                onRefresh: () async {
                  ref.invalidate(purchasesListStreamProvider);
                  ref.invalidate(catalogPricesCentsProvider);
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 116),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Tarjeta Principal de Saldo de Caja Única (#1D2B4F)
                      CashFundCard(
                        availableFundCents: availableCashCents,
                        shiftLabel: availableCashCents >= 0 ? 'Fondo Completo' : 'Saldo en Alerta',
                        onArqueoTap: () => _showArqueoModal(
                          context,
                          openingCents: _defaultOpeningBalanceCents,
                          outflowsCents: hasAnyDbPurchases ? allOutflowsCents : 1715000,
                          expectedCents: availableCashCents,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 2. Acción Principal Destacada: Nueva Compra de Material (#F4B23E)
                      NewPurchaseCtaCard(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => NewPurchaseScreen(
                                onNavigateTab: widget.onNavigateTab,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),

                      // 3. Selector de Período (Hoy / Mes / Corte #C-085)
                      PeriodSelectorPills(
                        selectedIndex: _selectedPeriodIndex,
                        monthLabel: 'Mes ($currentMonthName)',
                        batchLabel: 'Corte #C-085',
                        onPeriodChanged: (index) {
                          setState(() => _selectedPeriodIndex = index);
                        },
                      ),
                      const SizedBox(height: 14),

                      // 4. Resumen de Métricas Clave (3 KPIs)
                      KpiMetricsGrid(
                        totalSpentCents: periodSpentCents,
                        totalNetGrams: periodNetGrams,
                        totalWasteGrams: periodWasteGrams,
                        totalWeighings: periodWeighings,
                      ),
                      const SizedBox(height: 14),

                      // 5. Lote Activo de Salida / Acopio en Proceso (#1D2B4F)
                      ActiveBatchCard(
                        cutoffTitle: 'Corte #C-085 (Fundición)',
                        statusLabel: 'En Acopio',
                        totalAccumulatedCents: batchAccumulatedCents,
                        classifiedWeightGrams: batchClassifiedGrams,
                        classifiedPercent: batchPercent,
                        onGenerateCorteTap: () => widget.onNavigateTab?.call(3),
                      ),
                      const SizedBox(height: 14),

                      // 6. Desglose de Compra de Material por Tipo
                      MaterialsBreakdownSection(
                        purchases: hasAnyDbPurchases ? filteredPurchases : const [],
                        defaultPricesCents: pricesMap,
                        onCatalogTap: () => _showPriceCatalogSheet(context, pricesMap),
                      ),
                      const SizedBox(height: 14),

                      // 7. Últimos Pesajes Registrados
                      RecentWeighingsSection(
                        purchases: allPurchases,
                        onViewHistory: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PurchasesHistoryScreen(
                                onNavigateTab: widget.onNavigateTab,
                              ),
                            ),
                          );
                        },
                        onTapItem: (item) => _showTicketDetailSheet(context, item),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Modal de Arqueo Manual de Caja Única (Regla 6.7 MVP) ───────────────────
  void _showArqueoModal(
    BuildContext context, {
    required int openingCents,
    required int outflowsCents,
    required int expectedCents,
  }) {
    final countedController = TextEditingController(
      text: (expectedCents / 100.0).toStringAsFixed(2),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfacePure,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final parsedCounted = double.tryParse(countedController.text.replaceAll(',', '')) ?? 0.0;
            final countedCents = (parsedCounted * 100).round();
            final differenceCents = countedCents - expectedCents;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 28,
              ),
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
                  const SizedBox(height: 16),
                  const Text(
                    'Arqueo de Caja Única',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandDarkSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Corte manual a 2 decimales exactos (sin redondeo comercial)',
                    style: TextStyle(fontSize: 12, color: AppColors.brandMuted),
                  ),
                  const SizedBox(height: 16),
                  _buildArqueoRow(
                    'Saldo Inicial Registrado',
                    NumberFormatter.formatCurrency(openingCents / 100.0),
                    AppColors.brandDarkSurface,
                  ),
                  _buildArqueoRow(
                    'Egresos por Compras Pagadas',
                    '-${NumberFormatter.formatCurrency(outflowsCents / 100.0)}',
                    AppColors.warning,
                  ),
                  const Divider(height: 20),
                  _buildArqueoRow(
                    'Saldo Esperado en Caja',
                    NumberFormatter.formatCurrency(expectedCents / 100.0),
                    AppColors.brandDarkSurface,
                    isBold: true,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWarm,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderAmberInput),
                    ),
                    child: TextField(
                      controller: countedController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setModalState(() {}),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandDarkSurface,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        labelText: 'EFECTIVO CONTADO EN CAJA (MXN)',
                        labelStyle: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandMuted,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildArqueoRow(
                    'Diferencia de Arqueo',
                    '${differenceCents >= 0 ? '+' : '-'}${NumberFormatter.formatCurrency(differenceCents.abs() / 100.0)}',
                    differenceCents == 0
                        ? AppColors.success
                        : (differenceCents > 0 ? AppColors.info : AppColors.error),
                    isBold: true,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildArqueoRow(String label, String amount, Color color, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isBold ? 14 : 13,
                fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
                color: isBold ? AppColors.brandDarkSurface : AppColors.brandMuted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amount,
            style: TextStyle(
              fontSize: isBold ? 15 : 13,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ── Modal de Lista de Precios Predeterminada ───────────────────────────────
  void _showPriceCatalogSheet(BuildContext context, Map<MetalType, int> pricesMap) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfacePure,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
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
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Lista de Precios Activa (LST-0001)',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandDarkSurface,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.brandYellowLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Predeterminada',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandYellowDeep,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Precios por kilogramo propuestos automáticamente al comprar',
                style: TextStyle(fontSize: 12, color: AppColors.brandMuted),
              ),
              const SizedBox(height: 16),
              _buildPriceRow(MetalType.cobre, pricesMap[MetalType.cobre] ?? 14500, AppColors.colorCobre),
              _buildPriceRow(MetalType.bronce, pricesMap[MetalType.bronce] ?? 10500, AppColors.colorBronce),
              _buildPriceRow(MetalType.aluminio, pricesMap[MetalType.aluminio] ?? 3500, AppColors.colorAluminio),
              _buildPriceRow(MetalType.acero, pricesMap[MetalType.acero] ?? 700, AppColors.colorAcero),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPriceRow(MetalType mat, int priceCents, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Text(
                mat.displayName,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandDarkSurface,
                ),
              ),
            ],
          ),
          Text(
            '${NumberFormatter.formatCurrency(priceCents / 100.0)} / kg',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.brandDarkSurface,
            ),
          ),
        ],
      ),
    );
  }

  // ── Detalle Rápido de Ticket Pagado (Inmutable — Sin borrado físico) ───────
  void _showTicketDetailSheet(BuildContext context, PurchaseItem item) {
    final folioDate =
        '${item.purchaseDate.year}${item.purchaseDate.month.toString().padLeft(2, '0')}${item.purchaseDate.day.toString().padLeft(2, '0')}';
    final folio = 'CMP-$folioDate-${(item.id ?? 1).toString().padLeft(4, '0')}';

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfacePure,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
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
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    folio,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandDarkSurface,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.successBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'PAGADO (PAID)',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildArqueoRow(
                'Vendedor',
                item.supplierName ?? 'Mostrador',
                AppColors.brandDarkSurface,
              ),
              _buildArqueoRow(
                'Material',
                '${item.materialType.displayName} (${item.quality.displayName})',
                AppColors.brandDarkSurface,
              ),
              _buildArqueoRow(
                'Peso Bruto / Merma',
                '${NumberFormatter.formatNumber(item.grossQuantity)} kg / -${NumberFormatter.formatNumber(item.wasteQuantity)} kg',
                AppColors.brandMuted,
              ),
              _buildArqueoRow(
                'Peso Neto Liquidado',
                '${NumberFormatter.formatNumber(item.netQuantity)} kg',
                AppColors.brandDarkSurface,
              ),
              const Divider(height: 20),
              _buildArqueoRow(
                'Total Pagado (Exacto)',
                NumberFormatter.formatCurrency(item.totalCost),
                AppColors.brandDarkSurface,
                isBold: true,
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Resumen Operativo del Período ──────────────────────────────────────────
  void _showDaySummaryModal(
    BuildContext context, {
    required int totalSpentCents,
    required int totalNetGrams,
    required int totalWasteGrams,
    required int totalCount,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfacePure,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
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
              const SizedBox(height: 16),
              const Text(
                'Resumen Operativo • Caja Principal',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandDarkSurface,
                ),
              ),
              const SizedBox(height: 14),
              _buildArqueoRow('Pesajes registrados', '$totalCount', AppColors.brandDarkSurface),
              _buildArqueoRow(
                'Peso neto captado',
                '${NumberFormatter.formatNumber(totalNetGrams / 1000.0)} kg',
                AppColors.brandDarkSurface,
              ),
              _buildArqueoRow(
                'Merma descontada',
                '${NumberFormatter.formatNumber(totalWasteGrams / 1000.0)} kg',
                AppColors.warning,
              ),
              const Divider(height: 20),
              _buildArqueoRow(
                'Importe total pagado',
                NumberFormatter.formatCurrency(totalSpentCents / 100.0),
                AppColors.brandDarkSurface,
                isBold: true,
              ),
            ],
          ),
        );
      },
    );
  }
}
