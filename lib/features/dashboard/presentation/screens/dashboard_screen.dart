import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../purchases/data/repositories/purchase_tickets_repository.dart';
import '../../../purchases/presentation/screens/new_purchase_screen.dart';
import '../../../purchases/presentation/screens/purchases_history_screen.dart';
import '../widgets/active_batch_card.dart';
import '../widgets/cash_fund_card.dart';
import '../widgets/kpi_metrics_grid.dart';
import '../widgets/new_purchase_cta_card.dart';
import '../widgets/operator_header.dart';
import '../widgets/period_selector_pills.dart';
import '../widgets/recent_weighings_section.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const DashboardScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardCashSnapshot {
  final int openingBalanceCents;
  final bool isOpen;

  const _DashboardCashSnapshot({
    required this.openingBalanceCents,
    required this.isOpen,
  });
}

class _DashboardActiveBatch {
  final String pillLabel;
  final String title;
  final String statusLabel;
  final int totalAccumulatedCents;
  final int classifiedWeightGrams;

  const _DashboardActiveBatch({
    required this.pillLabel,
    required this.title,
    required this.statusLabel,
    required this.totalAccumulatedCents,
    required this.classifiedWeightGrams,
  });

  static const empty = _DashboardActiveBatch(
    pillLabel: 'Acopio',
    title: 'Sin corte activo',
    statusLabel: 'Sin Lote',
    totalAccumulatedCents: 0,
    classifiedWeightGrams: 0,
  );
}

final _dashboardCashRegisterProvider =
    StreamProvider.autoDispose<_DashboardCashSnapshot>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.cashRegister)
        ..orderBy([(t) => OrderingTerm.desc(t.isOpen)])
        ..limit(1))
      .watchSingleOrNull()
      .map(
        (row) => _DashboardCashSnapshot(
          openingBalanceCents: row?.openingBalanceCents ?? 0,
          isOpen: row?.isOpen ?? true,
        ),
      );
});

final _dashboardCashMovementsProvider =
    StreamProvider.autoDispose<List<CashMovement>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.cashMovements).watch();
});

final _dashboardActiveCutoffProvider =
    StreamProvider.autoDispose<DeliveryCutoff?>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.deliveryCutoffs)
        ..where((t) => t.status.equals('DRAFT'))
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
        ..limit(1))
      .watchSingleOrNull();
});

final _dashboardDeliveryPackagesProvider =
    StreamProvider.autoDispose.family<List<DeliveryPackage>, String>(
  (ref, cutoffId) {
    final db = ref.watch(databaseProvider);
    return (db.select(db.deliveryPackages)
          ..where((t) => t.deliveryCutoffId.equals(cutoffId)))
        .watch();
  },
);

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  static const int _targetCutoffCapacityGrams = 8340000;

  int _selectedPeriodIndex = 0; // 0: Hoy (Diario), 1: Mes, 2: Corte activo / Acopio

  List<PurchaseTicketAggregate> _filterTicketsByPeriod(
    List<PurchaseTicketAggregate> all,
    int periodIndex,
  ) {
    if (all.isEmpty) return const [];
    final now = DateTime.now();
    if (periodIndex == 0) {
      return all.where((agg) {
        final dt = DateTime.tryParse(agg.ticket.purchaseDate);
        return dt != null &&
            dt.year == now.year &&
            dt.month == now.month &&
            dt.day == now.day;
      }).toList();
    } else if (periodIndex == 1) {
      return all.where((agg) {
        final dt = DateTime.tryParse(agg.ticket.purchaseDate);
        return dt != null && dt.year == now.year && dt.month == now.month;
      }).toList();
    }
    return all;
  }

  @override
  Widget build(BuildContext context) {
    final paidTicketsAsync = ref.watch(paidPurchaseTicketsStreamProvider);
    final cashSnapshotAsync = ref.watch(_dashboardCashRegisterProvider);
    final cashMovementsAsync = ref.watch(_dashboardCashMovementsProvider);
    final activeCutoffAsync = ref.watch(_dashboardActiveCutoffProvider);

    final paidTickets =
        paidTicketsAsync.valueOrNull ?? const <PurchaseTicketAggregate>[];
    final cashSnapshot = cashSnapshotAsync.valueOrNull ??
        const _DashboardCashSnapshot(openingBalanceCents: 0, isOpen: true);
    final cashMovements =
        cashMovementsAsync.valueOrNull ?? const <CashMovement>[];
    final activeCutoff = activeCutoffAsync.valueOrNull;

    final activePackages = activeCutoff != null
        ? (ref
                .watch(_dashboardDeliveryPackagesProvider(activeCutoff.id))
                .valueOrNull ??
            const <DeliveryPackage>[])
        : const <DeliveryPackage>[];

    // Saldo real de caja única = saldo_inicial + ingresos - egresos (centavos exactos)
    final int openingBalanceCents = cashSnapshot.openingBalanceCents;
    final int totalInflowsCents = cashMovements
        .where((m) => m.direction == 'INFLOW')
        .fold<int>(0, (sum, m) => sum + m.amountCents);
    final int totalOutflowsCents = cashMovements
        .where((m) => m.direction == 'OUTFLOW')
        .fold<int>(0, (sum, m) => sum + m.amountCents);
    final int availableCashCents =
        openingBalanceCents + totalInflowsCents - totalOutflowsCents;

    // Métricas KPI reales desde `purchase_tickets` pagados (sin redondeo comercial)
    final filteredTickets =
        _filterTicketsByPeriod(paidTickets, _selectedPeriodIndex);
    final int periodSpentCents = filteredTickets.fold<int>(
      0,
      (sum, agg) =>
          sum +
          (agg.ticket.totalPaidCents > 0
              ? agg.ticket.totalPaidCents
              : agg.ticket.totalPayableCents),
    );
    final int periodNetGrams = filteredTickets.fold<int>(
      0,
      (sum, agg) => sum + agg.ticket.totalNetWeightGrams,
    );
    final int periodWasteGrams = filteredTickets.fold<int>(
      0,
      (sum, agg) => sum + agg.ticket.totalShrinkageWeightGrams,
    );
    final int periodWeighings = filteredTickets.fold<int>(
      0,
      (sum, agg) => sum + agg.items.length,
    );
    final String spentSubLabel = filteredTickets.isEmpty
        ? 'Sin compras'
        : '${filteredTickets.length} ${filteredTickets.length == 1 ? 'ticket' : 'tickets'}';

    // Pesajes recientes filtrados por el mismo período seleccionado (Hoy / Mes / Acopio)
    final filteredRecentItems = <RecentPurchaseItemRecord>[
      for (final agg in filteredTickets)
        for (final item in agg.items)
          RecentPurchaseItemRecord(ticket: agg.ticket, item: item),
    ]..sort((a, b) => b.item.createdAt.compareTo(a.item.createdAt));
    final visibleRecentItems = filteredRecentItems.take(20).toList();

    // Lote activo de salida (`delivery_cutoffs` con estado DRAFT)
    final _DashboardActiveBatch activeBatch;
    if (activeCutoff == null) {
      activeBatch = _DashboardActiveBatch.empty;
    } else {
      final dest = activeCutoff.destinationName.trim();
      final totalCents = activePackages.fold<int>(0, (sum, pkg) {
        final unitCents = pkg.salePricePerKgCents > 0
            ? pkg.salePricePerKgCents
            : pkg.referencePricePerKgCents;
        return sum + ((pkg.netWeightGrams * unitCents) / 1000.0).round();
      });
      final totalGrams = activePackages.fold<int>(
        0,
        (sum, pkg) => sum + pkg.netWeightGrams,
      );
      activeBatch = _DashboardActiveBatch(
        pillLabel: activeCutoff.folio,
        title: dest.isNotEmpty
            ? '${activeCutoff.folio} ($dest)'
            : activeCutoff.folio,
        statusLabel: 'En Acopio',
        totalAccumulatedCents: totalCents,
        classifiedWeightGrams: totalGrams,
      );
    }

    final int batchPercent = activeBatch.classifiedWeightGrams > 0
        ? ((activeBatch.classifiedWeightGrams / _targetCutoffCapacityGrams) *
                100)
            .round()
            .clamp(1, 100)
        : 0;

    final String cashShiftLabel = availableCashCents < 0
        ? 'Saldo en Alerta'
        : (availableCashCents == 0 ? 'Sin Fondo' : 'Fondo Disponible');

    final currentMonthName = DateFormatter.monthName(DateTime.now().month);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground, // #FBF9F5 exacto del HTML
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── TopBar fija con borde inferior #EFE9DC/70 como en el HTML ────
            OperatorHeader(
              operatorName: 'Operador Principal',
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
                  ref.invalidate(paidPurchaseTicketsStreamProvider);
                  ref.invalidate(_dashboardCashRegisterProvider);
                  ref.invalidate(_dashboardCashMovementsProvider);
                  ref.invalidate(_dashboardActiveCutoffProvider);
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
                        statusBadgeLabel:
                            cashSnapshot.isOpen ? 'CAJA ACTIVA' : 'CAJA CERRADA',
                        shiftLabel: cashShiftLabel,
                        onArqueoTap: () => _showArqueoModal(
                          context,
                          openingCents: openingBalanceCents,
                          inflowsCents: totalInflowsCents,
                          outflowsCents: totalOutflowsCents,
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

                      // 3. Selector de Período (Hoy / Mes / Acopio)
                      PeriodSelectorPills(
                        selectedIndex: _selectedPeriodIndex,
                        monthLabel: 'Mes ($currentMonthName)',
                        batchLabel: activeBatch.pillLabel,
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
                        trendLabel: spentSubLabel,
                      ),
                      const SizedBox(height: 14),

                      // 5. Lote Activo de Salida / Acopio en Proceso (#1D2B4F)
                      ActiveBatchCard(
                        cutoffTitle: activeBatch.title,
                        statusLabel: activeBatch.statusLabel,
                        totalAccumulatedCents: activeBatch.totalAccumulatedCents,
                        classifiedWeightGrams: activeBatch.classifiedWeightGrams,
                        classifiedPercent: batchPercent,
                        onGenerateCorteTap: () => widget.onNavigateTab?.call(3),
                      ),
                      const SizedBox(height: 14),

                      // 6. Últimos Pesajes Registrados (filtrados por período, Top 20)
                      RecentWeighingsSection(
                        items: visibleRecentItems,
                        onViewHistory: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PurchasesHistoryScreen(
                                onNavigateTab: widget.onNavigateTab,
                              ),
                            ),
                          );
                        },
                        onTapItem: (record) {
                          final parentTicket = paidTickets
                              .where((t) => t.ticket.id == record.ticket.id)
                              .firstOrNull;
                          _showTicketDetailSheet(
                            context,
                            parentTicket ??
                                PurchaseTicketAggregate(
                                  ticket: record.ticket,
                                  items: [record.item],
                                ),
                          );
                        },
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
    required int inflowsCents,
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
                    'Ingresos / Refuerzos',
                    '+${NumberFormatter.formatCurrency(inflowsCents / 100.0)}',
                    AppColors.success,
                  ),
                  _buildArqueoRow(
                    'Egresos Totales en Caja',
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

  // ── Detalle Rápido de Ticket Pagado (Inmutable — Sin borrado físico) ───────
  void _showTicketDetailSheet(
    BuildContext context,
    PurchaseTicketAggregate agg,
  ) {
    final ticket = agg.ticket;
    final parsedDate =
        DateTime.tryParse(ticket.purchaseDate) ?? DateTime.now();
    final paidCents = ticket.totalPaidCents > 0
        ? ticket.totalPaidCents
        : ticket.totalPayableCents;
    final paymentLabel =
        ticket.paymentMethod == 'SPEI_TRANSFER' ? 'SPEI' : 'Efectivo';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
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
                  Expanded(
                    child: Text(
                      ticket.folio,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandDarkSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                (ticket.sellerName != null &&
                        ticket.sellerName!.trim().isNotEmpty)
                    ? ticket.sellerName!.trim()
                    : 'Mostrador',
                AppColors.brandDarkSurface,
              ),
              _buildArqueoRow(
                'Fecha / Pago',
                '${DateFormatter.formatDate(parsedDate)} ${DateFormatter.formatTime12h(parsedDate)} • $paymentLabel',
                AppColors.brandMuted,
              ),
              const Divider(height: 20),
              Text(
                'MATERIALES (${agg.items.length})',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandMuted,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              ...agg.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.materialName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brandDarkSurface,
                              ),
                            ),
                            Text(
                              '${NumberFormatter.formatWeight(item.netWeightGrams / 1000.0, 'kg')} neto • ${NumberFormatter.formatCurrency(item.pricePerKgCents / 100.0)}/kg',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.brandMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        NumberFormatter.formatCurrency(
                          item.lineTotalCents / 100.0,
                        ),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandDarkSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 20),
              _buildArqueoRow(
                'Total Calculado',
                NumberFormatter.formatCurrency(
                  ticket.totalPayableCents / 100.0,
                ),
                AppColors.brandMuted,
              ),
              _buildArqueoRow(
                'Total Pagado (Exacto)',
                NumberFormatter.formatCurrency(paidCents / 100.0),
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
