import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/material_types.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/floating_nav_bar.dart';
import '../../../dashboard/presentation/widgets/operator_header.dart';
import '../../domain/entities/purchase_item.dart';
import '../providers/purchases_provider.dart';
import '../widgets/export_purchases_history_modal.dart';
import 'new_purchase_screen.dart';

enum _HistoryPeriodFilter { all, day, week, month, range }

enum _HistoryCategoryFilter { all, nonFerrous, ferrous }

/// Pantalla de Historial / Registro de Compras (`purchase_tickets` MVP v1.0).
/// 100% Offline-First, precisión entera (centavos/gramos, redondeo `none`) e inmutabilidad transaccional (cancelación lógica sin borrado físico).
class PurchasesHistoryScreen extends ConsumerStatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const PurchasesHistoryScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  ConsumerState<PurchasesHistoryScreen> createState() =>
      _PurchasesHistoryScreenState();
}

class _PurchasesHistoryScreenState
    extends ConsumerState<PurchasesHistoryScreen> {
  static const String _cancelledTicketsKey = 'mvp_cancelled_purchase_ids_v1';

  _HistoryPeriodFilter _periodFilter = _HistoryPeriodFilter.all;
  _HistoryCategoryFilter _categoryFilter = _HistoryCategoryFilter.all;
  MetalType? _selectedMaterial;

  DateTime _rangeStart = DateTime.now().subtract(const Duration(days: 30));
  DateTime _rangeEnd = DateTime.now();
  DateTime? _appliedRangeStart;
  DateTime? _appliedRangeEnd;

  Set<int> _cancelledPurchaseIds = <int>{};
  String? _toastMessage;
  Timer? _toastTimer;

  @override
  void initState() {
    super.initState();
    _loadCancelledTicketIds();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadCancelledTicketIds() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_cancelledTicketsKey) ?? const [];
    if (!mounted) return;
    setState(() {
      _cancelledPurchaseIds = saved
          .map((e) => int.tryParse(e))
          .whereType<int>()
          .toSet();
    });
  }

  Future<void> _markTicketCancelled(PurchaseItem item) async {
    if (item.id == null) return;
    final folio = _buildFolio(item);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfacePure,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Cancelar Ticket de Compra',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.brandDarkSurface,
          ),
        ),
        content: Text(
          'El ticket $folio pasará a estado CANCELLED sin borrado físico (regla de auditoría MVP v1.0) y se excluirá de los totales vigentes.',
          style: const TextStyle(fontSize: 12.5, color: AppColors.brandMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Conservar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Cancelar Ticket'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final updated = {..._cancelledPurchaseIds, item.id!};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _cancelledTicketsKey,
      updated.map((e) => e.toString()).toList(),
    );
    if (!mounted) return;
    setState(() => _cancelledPurchaseIds = updated);
    _showToast('Ticket $folio marcado como CANCELLED (sin borrado físico)');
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

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _rangeStart : _rangeEnd;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _rangeStart = picked;
        if (_rangeStart.isAfter(_rangeEnd)) {
          _rangeEnd = picked;
        }
      } else {
        _rangeEnd = picked;
        if (_rangeEnd.isBefore(_rangeStart)) {
          _rangeStart = picked;
        }
      }
    });
  }

  List<PurchaseItem> _applyFilters(List<PurchaseItem> all) {
    final now = DateTime.now();
    return all.where((item) {
      // 1. Period filter
      final d = item.purchaseDate;
      final matchesPeriod = switch (_periodFilter) {
        _HistoryPeriodFilter.all => true,
        _HistoryPeriodFilter.day =>
          d.year == now.year && d.month == now.month && d.day == now.day,
        _HistoryPeriodFilter.week =>
          d.isAfter(now.subtract(const Duration(days: 7))),
        _HistoryPeriodFilter.month =>
          d.year == now.year && d.month == now.month,
        _HistoryPeriodFilter.range => () {
            final start = _appliedRangeStart ?? _rangeStart;
            final end = _appliedRangeEnd ?? _rangeEnd;
            final startDay = DateTime(start.year, start.month, start.day);
            final endDay = DateTime(end.year, end.month, end.day, 23, 59, 59);
            return !d.isBefore(startDay) && !d.isAfter(endDay);
          }(),
      };
      if (!matchesPeriod) return false;

      // 2. Category filter (Ferrosos = Acero; No Ferrosos = Cobre, Bronce, Aluminio)
      final isFerrous = item.materialType == MetalType.acero;
      final matchesCategory = switch (_categoryFilter) {
        _HistoryCategoryFilter.all => true,
        _HistoryCategoryFilter.ferrous => isFerrous,
        _HistoryCategoryFilter.nonFerrous => !isFerrous,
      };
      if (!matchesCategory) return false;

      // 3. Material filter
      if (_selectedMaterial != null && item.materialType != _selectedMaterial) {
        return false;
      }

      return true;
    }).toList();
  }

  String get _periodLabel => switch (_periodFilter) {
        _HistoryPeriodFilter.all => 'Todos',
        _HistoryPeriodFilter.day => 'Día',
        _HistoryPeriodFilter.week => 'Semana',
        _HistoryPeriodFilter.month => 'Mensual',
        _HistoryPeriodFilter.range =>
          '${DateFormatter.formatDate(_appliedRangeStart ?? _rangeStart)} - ${DateFormatter.formatDate(_appliedRangeEnd ?? _rangeEnd)}',
      };

  String get _categoryLabel => switch (_categoryFilter) {
        _HistoryCategoryFilter.all => 'Todas',
        _HistoryCategoryFilter.nonFerrous => 'No Ferrosos',
        _HistoryCategoryFilter.ferrous => 'Ferrosos',
      };

  Future<void> _openExportModal({
    required List<PurchaseItem> filtered,
    required int totalSpentCents,
    required int totalNetGrams,
    required int totalWasteGrams,
    required double wastePct,
  }) async {
    final config = await showModalBottomSheet<ExportPurchasesHistoryConfig>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExportPurchasesHistoryModal(
        periodLabel: _periodLabel,
        categoryLabel: _categoryLabel,
        recordCount: filtered.length,
        totalSpentCents: totalSpentCents,
      ),
    );
    if (config == null || !mounted) return;

    await _executeExport(
      config: config,
      filtered: filtered,
      totalSpentCents: totalSpentCents,
      totalNetGrams: totalNetGrams,
      totalWasteGrams: totalWasteGrams,
      wastePct: wastePct,
    );
  }

  Future<void> _executeExport({
    required ExportPurchasesHistoryConfig config,
    required List<PurchaseItem> filtered,
    required int totalSpentCents,
    required int totalNetGrams,
    required int totalWasteGrams,
    required double wastePct,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final reportsDir = Directory(p.join(docsDir.path, 'reports'));
    if (!reportsDir.existsSync()) {
      await reportsDir.create(recursive: true);
    }
    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';

    final String fileName =
        'historial_compras_$stamp.${config.format.extension}';
    final String filePath = p.join(reportsDir.path, fileName);

    if (config.format == PurchasesExportFormat.excelCsv) {
      final buffer = StringBuffer('\uFEFF'); // UTF-8 BOM para Excel
      if (config.includeFinancialSummary) {
        buffer.writeln('Resumen Financiero,Valor');
        buffer.writeln(
          'Total Gastado MXN,"${NumberFormatter.formatCurrency(totalSpentCents / 100.0)}"',
        );
        buffer.writeln(
          'Material Neto kg,${(totalNetGrams / 1000.0).toStringAsFixed(2)}',
        );
        buffer.writeln(
          'Merma kg,${(totalWasteGrams / 1000.0).toStringAsFixed(2)} (${wastePct.toStringAsFixed(1)}%)',
        );
        buffer.writeln('');
      }
      final headers = <String>[
        'Folio',
        'Fecha',
        'Material',
        'Calidad',
        if (config.includeSellerAndRate) 'Vendedor',
        'Estado',
        'Peso Bruto (kg)',
        'Merma (kg)',
        'Peso Neto (kg)',
        if (config.includeSellerAndRate) 'Tarifa/kg (MXN)',
        'Total Pagado (MXN)',
      ];
      buffer.writeln(headers.join(','));
      for (final item in filtered) {
        final isCancelled =
            item.id != null && _cancelledPurchaseIds.contains(item.id);
        final cols = <String>[
          _buildFolio(item),
          DateFormatter.formatDate(item.purchaseDate),
          item.materialType.displayName,
          item.quality.displayName,
          if (config.includeSellerAndRate)
            '"${(item.supplierName ?? 'Mostrador').replaceAll('"', '""')}"',
          isCancelled ? 'CANCELLED' : 'PAID',
          item.grossQuantity.toStringAsFixed(2),
          item.wasteQuantity.toStringAsFixed(2),
          item.netQuantity.toStringAsFixed(2),
          if (config.includeSellerAndRate) item.unitPrice.toStringAsFixed(2),
          item.totalCost.toStringAsFixed(2),
        ];
        buffer.writeln(cols.join(','));
      }
      await File(filePath).writeAsString(buffer.toString());
    } else {
      final summaryHtml = config.includeFinancialSummary
          ? '<div style="background:#141E38;color:#fff;padding:14px;border-radius:12px;margin:12px 0;">'
              '<strong>Total Gastado:</strong> ${NumberFormatter.formatCurrency(totalSpentCents / 100.0)} MXN &nbsp;|&nbsp; '
              '<strong>Material Neto:</strong> ${NumberFormatter.formatNumber(totalNetGrams / 1000.0)} kg &nbsp;|&nbsp; '
              '<strong>Merma:</strong> ${NumberFormatter.formatNumber(totalWasteGrams / 1000.0)} kg (${wastePct.toStringAsFixed(1)}%)'
              '</div>'
          : '';
      final sellerTh = config.includeSellerAndRate
          ? '<th>Vendedor</th><th>Tarifa/kg</th>'
          : '';
      final rows = filtered.map((item) {
        final isCancelled =
            item.id != null && _cancelledPurchaseIds.contains(item.id);
        final sellerTd = config.includeSellerAndRate
            ? '<td>${item.supplierName ?? 'Mostrador'}</td><td style="text-align:right">${NumberFormatter.formatCurrency(item.unitPrice)}</td>'
            : '';
        return '<tr>'
            '<td>${_buildFolio(item)}</td>'
            '<td>${DateFormatter.formatDate(item.purchaseDate)}</td>'
            '<td>${item.materialType.displayName} (${item.quality.displayName})</td>'
            '$sellerTd'
            '<td>${isCancelled ? 'CANCELLED' : 'PAID'}</td>'
            '<td style="text-align:right">${NumberFormatter.formatNumber(item.grossQuantity)} kg</td>'
            '<td style="text-align:right">${NumberFormatter.formatNumber(item.netQuantity)} kg</td>'
            '<td style="text-align:right">${NumberFormatter.formatCurrency(item.totalCost)}</td>'
            '</tr>';
      }).join('\n');

      final html = '''<!DOCTYPE html>
<html lang="es"><head><meta charset="utf-8" /><title>Registro de Compras</title>
<style>body{font-family:sans-serif;color:#141E38;padding:24px;}table{width:100%;border-collapse:collapse;margin-top:14px;}th,td{border:1px solid #E5E0D5;padding:8px;font-size:13px;text-align:left;}th{background:#FFF4E0;}</style></head>
<body>
<h1>Registro de Compras — MatApp (Sin QR)</h1>
<p><strong>Período:</strong> $_periodLabel • <strong>Categoría:</strong> $_categoryLabel • <strong>Registros:</strong> ${filtered.length} • <strong>Generado:</strong> ${DateFormatter.formatDate(now)} ${DateFormatter.formatTime12h(now)}</p>
$summaryHtml
<table><thead><tr><th>Folio</th><th>Fecha</th><th>Material</th>$sellerTh<th>Estado</th><th>Bruto</th><th>Neto</th><th>Total</th></tr></thead>
<tbody>$rows</tbody></table></body></html>''';
      await File(filePath).writeAsString(html);
    }

    if (config.action == PurchasesExportAction.whatsapp ||
        config.action == PurchasesExportAction.email) {
      final shareSummary =
          'Reporte de Compras MatApp ($_periodLabel | $_categoryLabel)\n'
          'Registros: ${filtered.length}\n'
          'Total Gastado: ${NumberFormatter.formatCurrency(totalSpentCents / 100.0)} MXN\n'
          'Material Neto: ${NumberFormatter.formatNumber(totalNetGrams / 1000.0)} kg\n'
          'Archivo local: $filePath';
      await Clipboard.setData(ClipboardData(text: shareSummary));
      final channel = config.action == PurchasesExportAction.whatsapp
          ? 'WhatsApp'
          : 'Correo';
      _showToast(
        'Reporte $fileName listo y resumen copiado para $channel',
      );
      return;
    }

    _showToast('Reporte $fileName guardado localmente');
  }

  String _buildFolio(PurchaseItem item) {
    final d = item.purchaseDate;
    final datePart =
        '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
    return 'CMP-$datePart-${(item.id ?? 1).toString().padLeft(4, '0')}';
  }

  void _openTicketDetail(PurchaseItem item) {
    final folio = _buildFolio(item);
    final isCancelled =
        item.id != null && _cancelledPurchaseIds.contains(item.id);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfacePure,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderWarm,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isCancelled
                        ? const Color(0xFFFEF2F2)
                        : const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isCancelled ? 'CANCELADO' : 'PAGADO (PAID)',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: isCancelled
                          ? AppColors.error
                          : const Color(0xFF047857),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDetailLine('Fecha', DateFormatter.formatDate(item.purchaseDate)),
            _buildDetailLine('Vendedor', item.supplierName ?? 'Mostrador'),
            _buildDetailLine(
              'Material',
              '${item.materialType.displayName} • Calidad ${item.quality.displayName}',
            ),
            _buildDetailLine(
              'Peso Bruto',
              '${NumberFormatter.formatNumber(item.grossQuantity)} kg',
            ),
            _buildDetailLine(
              'Merma Descontada',
              '-${NumberFormatter.formatNumber(item.wasteQuantity)} kg (${item.wastePercentage.toStringAsFixed(1)}%)',
            ),
            _buildDetailLine(
              'Peso Neto Liquidado',
              '${NumberFormatter.formatNumber(item.netQuantity)} kg',
            ),
            _buildDetailLine(
              'Precio / kg',
              NumberFormatter.formatCurrency(item.unitPrice),
            ),
            const Divider(height: 20),
            _buildDetailLine(
              'Total Pagado (Exacto 2d)',
              NumberFormatter.formatCurrency(item.totalCost),
              bold: true,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final purchasesAsync = ref.watch(purchasesListStreamProvider);
    final allPurchases = purchasesAsync.valueOrNull ?? const <PurchaseItem>[];
    final filtered = _applyFilters(allPurchases);

    // Solo los tickets vigentes (PAID, no cancelados) suman a los totales del período
    final activeFiltered = filtered
        .where(
          (p) => p.id == null || !_cancelledPurchaseIds.contains(p.id),
        )
        .toList();

    final int totalSpentCents = activeFiltered.fold<int>(
      0,
      (sum, item) => sum + (item.totalCost * 100).round(),
    );
    final int totalNetGrams = activeFiltered.fold<int>(
      0,
      (sum, item) => sum + (item.netQuantity * 1000).round(),
    );
    final int totalWasteGrams = activeFiltered.fold<int>(
      0,
      (sum, item) => sum + (item.wasteQuantity * 1000).round(),
    );
    final int totalGrossGrams = totalNetGrams + totalWasteGrams;
    final double wastePct = totalGrossGrams > 0
        ? (totalWasteGrams / totalGrossGrams) * 100.0
        : 0.0;

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFF8F7F2),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                // ── TopAppBar Homologada ────────────────────────────────────
                OperatorHeader(
                  operatorName: 'Alex Harrison',
                  operatorRole: 'Comprador • Caja Principal',
                  onNotificationTap: () => _showToast(
                    '${activeFiltered.length} tickets pagados en el filtro actual',
                  ),
                ),

                // ── Contenido Desplazable ───────────────────────────────────
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.brandDarkSurface,
                    backgroundColor: AppColors.brandYellow,
                    onRefresh: () async {
                      ref.invalidate(purchasesListStreamProvider);
                      await _loadCancelledTicketIds();
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 126),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Back pill contextual hacia Inicio
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfacePure,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: const Color(0xFFE5E0D5),
                                ),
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
                                    'Inicio',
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
                          const SizedBox(height: 10),

                          // 1. Section Title & Export / Refresh Actions
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Registro de Compras',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.brandDarkSurface,
                                        letterSpacing: -0.4,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Historial de materiales y pesaje',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.brandYellow,
                                  foregroundColor: AppColors.brandDarkSurface,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: const BorderSide(
                                      color: Color(0xFFE5E0D5),
                                    ),
                                  ),
                                ),
                                onPressed: () => _openExportModal(
                                  filtered: filtered,
                                  totalSpentCents: totalSpentCents,
                                  totalNetGrams: totalNetGrams,
                                  totalWasteGrams: totalWasteGrams,
                                  wastePct: wastePct,
                                ),
                                icon: const Icon(
                                  Icons.download_rounded,
                                  size: 17,
                                ),
                                label: const Text(
                                  'Exportar',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () {
                                  ref.invalidate(purchasesListStreamProvider);
                                  _showToast('Registro actualizado');
                                },
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfacePure,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFFE5E0D5),
                                    ),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.refresh_rounded,
                                      size: 20,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // 2. Hero Summary Card (Midnight Navy #141E38)
                          _buildHeroSummaryCard(
                            totalSpentCents: totalSpentCents,
                            totalNetGrams: totalNetGrams,
                            totalWasteGrams: totalWasteGrams,
                            wastePct: wastePct,
                          ),
                          const SizedBox(height: 14),

                          // 3. Period Segmented Pills (Día, Semana, Mensual, Rango)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.surfacePure,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFE5E0D5),
                              ),
                              boxShadow: const [AppShadows.soft],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildPeriodBtn(
                                    label: 'Día',
                                    active: _periodFilter ==
                                        _HistoryPeriodFilter.day,
                                    onTap: () => setState(
                                      () => _periodFilter =
                                          _periodFilter ==
                                                  _HistoryPeriodFilter.day
                                              ? _HistoryPeriodFilter.all
                                              : _HistoryPeriodFilter.day,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: _buildPeriodBtn(
                                    label: 'Semana',
                                    active: _periodFilter ==
                                        _HistoryPeriodFilter.week,
                                    onTap: () => setState(
                                      () => _periodFilter =
                                          _periodFilter ==
                                                  _HistoryPeriodFilter.week
                                              ? _HistoryPeriodFilter.all
                                              : _HistoryPeriodFilter.week,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: _buildPeriodBtn(
                                    label: 'Mensual',
                                    active: _periodFilter ==
                                        _HistoryPeriodFilter.month,
                                    onTap: () => setState(
                                      () => _periodFilter =
                                          _periodFilter ==
                                                  _HistoryPeriodFilter.month
                                              ? _HistoryPeriodFilter.all
                                              : _HistoryPeriodFilter.month,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: _buildPeriodBtn(
                                    label: 'Rango',
                                    icon: Icons.date_range_rounded,
                                    active: _periodFilter ==
                                        _HistoryPeriodFilter.range,
                                    onTap: () => setState(
                                      () => _periodFilter =
                                          _HistoryPeriodFilter.range,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Date Range Picker (Visible when Rango is selected)
                          if (_periodFilter == _HistoryPeriodFilter.range) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildDateBox(
                                    label: 'FECHA INICIO',
                                    date: _rangeStart,
                                    onTap: () => _pickDate(isStart: true),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _buildDateBox(
                                    label: 'FECHA FIN',
                                    date: _rangeEnd,
                                    onTap: () => _pickDate(isStart: false),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: AppColors.surfacePure,
                                      foregroundColor:
                                          AppColors.brandDarkSurface,
                                      side: const BorderSide(
                                        color: Color(0xFFE5E0D5),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _appliedRangeStart = null;
                                        _appliedRangeEnd = null;
                                        _periodFilter =
                                            _HistoryPeriodFilter.all;
                                      });
                                    },
                                    child: const Text(
                                      'Limpiar',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.brandYellow,
                                      foregroundColor:
                                          AppColors.brandDarkSurface,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _appliedRangeStart = _rangeStart;
                                        _appliedRangeEnd = _rangeEnd;
                                      });
                                      _showToast('Rango de fechas aplicado');
                                    },
                                    child: const Text(
                                      'Aplicar',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 12),

                          // 4. Category Chips
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _buildCategoryChip(
                                  label: 'Todas las categorías',
                                  selected: _categoryFilter ==
                                      _HistoryCategoryFilter.all,
                                  onTap: () => setState(
                                    () => _categoryFilter =
                                        _HistoryCategoryFilter.all,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _buildCategoryChip(
                                  label: 'No Ferrosos',
                                  selected: _categoryFilter ==
                                      _HistoryCategoryFilter.nonFerrous,
                                  onTap: () => setState(
                                    () => _categoryFilter =
                                        _HistoryCategoryFilter.nonFerrous,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _buildCategoryChip(
                                  label: 'Ferrosos',
                                  selected: _categoryFilter ==
                                      _HistoryCategoryFilter.ferrous,
                                  onTap: () => setState(
                                    () => _categoryFilter =
                                        _HistoryCategoryFilter.ferrous,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),

                          // 5. Material Horizontal Chips
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _buildMaterialChip(
                                  label: 'Todos',
                                  selected: _selectedMaterial == null,
                                  showCheck: true,
                                  onTap: () =>
                                      setState(() => _selectedMaterial = null),
                                ),
                                const SizedBox(width: 8),
                                ...MetalType.values.map(
                                  (metal) => Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: _buildMaterialChip(
                                      label: metal.displayName,
                                      selected: _selectedMaterial == metal,
                                      showCheck: false,
                                      onTap: () => setState(
                                        () => _selectedMaterial = metal,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // 6. Purchase Records List
                          if (filtered.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                vertical: 32,
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfacePure,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFE5E0D5),
                                ),
                              ),
                              child: const Column(
                                children: [
                                  Icon(
                                    Icons.receipt_long_outlined,
                                    size: 36,
                                    color: AppColors.brandMuted,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'No hay compras en este filtro',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Prueba cambiando el período, categoría o material.',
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
                            ...filtered.map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _buildPurchaseRecordCard(item),
                              ),
                            ),
                        ],
                      ),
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

      // ── Cápsula Inferior Flotante Obligatoria (Inicio activo = index 0) ────
      bottomNavigationBar: FloatingAmberBottomNav(
        currentIndex: 0,
        onTabSelected: (index) {
          if (index == 0) {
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

  Widget _buildHeroSummaryCard({
    required int totalSpentCents,
    required int totalNetGrams,
    required int totalWasteGrams,
    required double wastePct,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.brandDarkSurface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [AppShadows.cardDark],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned(
              right: -28,
              top: -28,
              child: Container(
                width: 128,
                height: 128,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.brandYellow.withValues(alpha: 0.12),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'TOTAL GASTADO',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.white.withValues(alpha: 0.72),
                          letterSpacing: 0.7,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Resumen del período',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandYellow,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          NumberFormatter.formatCurrency(
                            totalSpentCents / 100.0,
                          ),
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'MXN',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandYellow,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Divider(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'MATERIAL NETO',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white.withValues(alpha: 0.62),
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '${NumberFormatter.formatNumber(totalNetGrams / 1000.0)} kg',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF4ADE80),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'MERMA (${wastePct.toStringAsFixed(1)}%)',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white.withValues(alpha: 0.62),
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '${NumberFormatter.formatNumber(totalWasteGrams / 1000.0)} kg',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brandYellow,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodBtn({
    required String label,
    IconData? icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: active ? AppColors.brandYellow : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 15,
                  color: active
                      ? AppColors.brandDarkSurface
                      : const Color(0xFF64748B),
                ),
                const SizedBox(width: 3),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  color: active
                      ? AppColors.brandDarkSurface
                      : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateBox({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.surfacePure,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E0D5)),
          boxShadow: const [AppShadows.soft],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormatter.formatDate(date),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandDarkSurface,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.calendar_today_rounded,
              size: 16,
              color: Color(0xFF64748B),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandDarkSurface : AppColors.surfacePure,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? AppColors.brandDarkSurface
                : const Color(0xFFE5E0D5),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildMaterialChip({
    required String label,
    required bool selected,
    required bool showCheck,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandDarkSurface : AppColors.surfacePure,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.brandDarkSurface
                : const Color(0xFFE5E0D5),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showCheck && selected) ...[
              const Icon(Icons.check_rounded, size: 15, color: Colors.white),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? Colors.white : AppColors.brandDarkSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPurchaseRecordCard(PurchaseItem item) {
    final isCancelled =
        item.id != null && _cancelledPurchaseIds.contains(item.id);
    final isCopper = item.materialType == MetalType.cobre;
    final isBronze = item.materialType == MetalType.bronce;

    final Color badgeBg = isCopper
        ? const Color(0xFFFFF4E0)
        : isBronze
            ? const Color(0xFFFEF3C7)
            : AppColors.brandDarkSurface.withValues(alpha: 0.08);
    final Color badgeText = isCopper
        ? const Color(0xFFB45309)
        : isBronze
            ? const Color(0xFF92400E)
            : AppColors.brandDarkSurface;
    final Color badgeBorder = isCopper
        ? AppColors.brandYellow.withValues(alpha: 0.45)
        : isBronze
            ? const Color(0xFFFCD34D)
            : AppColors.brandDarkSurface.withValues(alpha: 0.18);

    return GestureDetector(
      onTap: () => _openTicketDetail(item),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.surfacePure,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isCancelled
                ? const Color(0xFFFECACA)
                : const Color(0xFFE5E0D5),
          ),
          boxShadow: const [AppShadows.soft],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row: Material + Calidad + Fecha
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: badgeBorder),
                        ),
                        child: Text(
                          item.materialType.displayName.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: badgeText,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F7F2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Calidad: ${item.quality.displayName}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                      if (isCancelled)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'CANCELADO',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  DateFormatter.formatDate(item.purchaseDate),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 2-Column Weight Box (PESO BRUTO | PESO NETO)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F7F2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            'PESO BRUTO',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF64748B),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${NumberFormatter.formatNumber(item.grossQuantity)} kg',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandDarkSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: Color(0xFFE5E0D5),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            'PESO NETO',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF64748B),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${NumberFormatter.formatNumber(item.netQuantity)} kg',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF006E28),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Footer Row: Total pagado + Vendedor + Cancelar (auditoría sin borrado físico)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total pagado',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      Text(
                        NumberFormatter.formatCurrency(item.totalCost),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: isCancelled
                              ? AppColors.brandMuted
                              : AppColors.brandDarkSurface,
                          decoration: isCancelled
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      Text(
                        '${NumberFormatter.formatCurrency(item.unitPrice)} / kg',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                if (item.supplierName != null &&
                    item.supplierName!.trim().isNotEmpty) ...[
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 4, right: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.person_rounded,
                            size: 15,
                            color: Color(0xFF64748B),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              item.supplierName!.trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (!isCancelled)
                  Tooltip(
                    message: 'Cancelar ticket (sin borrado físico)',
                    child: InkWell(
                      onTap: () => _markTicketCancelled(item),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F7F2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.cancel_outlined,
                          size: 19,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailLine(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
              color: bold ? AppColors.brandDarkSurface : AppColors.brandMuted,
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: bold ? 15 : 13,
                fontWeight: FontWeight.w800,
                color: AppColors.brandDarkSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
