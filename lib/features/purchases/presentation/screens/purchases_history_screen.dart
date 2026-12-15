import 'dart:async';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/file_export_service.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/utils/uuid_generator.dart';
import '../../../../core/widgets/floating_nav_bar.dart';
import '../../../catalogs/data/repositories/catalogs_repository.dart';
import '../../../dashboard/presentation/widgets/operator_header.dart';
import '../../data/repositories/purchase_tickets_repository.dart';
import '../providers/purchases_provider.dart';
import '../widgets/export_purchases_history_modal.dart';
import 'new_purchase_screen.dart';

enum _HistoryPeriodFilter { day, week, month, range }

/// Pantalla de Historial / Registro de Compras (`purchase_tickets` + `purchase_ticket_items`).
/// 100% Offline-First, filtro `Día` activo por defecto, precisión entera (centavos/gramos)
/// e inmutabilidad transaccional (cancelación lógica sin borrado físico).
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
  // Por defecto el filtro de tiempo DÍA está activo
  _HistoryPeriodFilter _periodFilter = _HistoryPeriodFilter.day;
  String? _selectedClassificationId; // null = Todas las categorías
  String? _selectedMaterialId; // null = Todos

  DateTime _rangeStart = DateTime.now().subtract(const Duration(days: 7));
  DateTime _rangeEnd = DateTime.now();
  DateTime? _appliedRangeStart;
  DateTime? _appliedRangeEnd;

  List<MaterialClassification> _classifications = const [];
  List<CatalogMaterial> _materials = const [];

  String? _toastMessage;
  Timer? _toastTimer;

  @override
  void initState() {
    super.initState();
    _loadFilterCatalogs();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadFilterCatalogs() async {
    final repo = ref.read(catalogsRepositoryProvider);
    final results = await Future.wait([
      repo.getMaterialClassifications(),
      repo.getCatalogMaterials(),
    ]);
    if (!mounted) return;
    setState(() {
      _classifications = results[0] as List<MaterialClassification>;
      _materials = results[1] as List<CatalogMaterial>;
    });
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

  DateTime _parseTicketDateLocal(PurchaseTicket ticket) {
    final parsed = DateTime.tryParse(ticket.purchaseDate) ??
        DateTime.tryParse(ticket.createdAt) ??
        DateTime.now();
    return parsed.toLocal();
  }

  bool _matchesPeriod(DateTime dateLocal) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);

    switch (_periodFilter) {
      case _HistoryPeriodFilter.day:
        return dateLocal.year == now.year &&
            dateLocal.month == now.month &&
            dateLocal.day == now.day;
      case _HistoryPeriodFilter.week:
        final weekStart = todayStart.subtract(const Duration(days: 6));
        return !dateLocal.isBefore(weekStart) && !dateLocal.isAfter(todayEnd);
      case _HistoryPeriodFilter.month:
        return dateLocal.year == now.year && dateLocal.month == now.month;
      case _HistoryPeriodFilter.range:
        final start = _appliedRangeStart ?? _rangeStart;
        final end = _appliedRangeEnd ?? _rangeEnd;
        final startDay = DateTime(start.year, start.month, start.day);
        final endDay = DateTime(end.year, end.month, end.day, 23, 59, 59, 999);
        return !dateLocal.isBefore(startDay) && !dateLocal.isAfter(endDay);
    }
  }

  List<PurchaseTicketAggregate> _applyFilters(
    List<PurchaseTicketAggregate> all,
  ) {
    final hasDetailFilter =
        _selectedClassificationId != null || _selectedMaterialId != null;

    final result = <PurchaseTicketAggregate>[];
    for (final agg in all) {
      if (agg.ticket.status != 'PAID') continue;
      final localDate = _parseTicketDateLocal(agg.ticket);
      if (!_matchesPeriod(localDate)) continue;

      if (!hasDetailFilter) {
        result.add(agg);
        continue;
      }

      final matchingItems = agg.items.where((item) {
        final matchesClass = _selectedClassificationId == null ||
            item.classificationId == _selectedClassificationId;
        final matchesMat = _selectedMaterialId == null ||
            item.materialId == _selectedMaterialId;
        return matchesClass && matchesMat;
      }).toList();

      if (matchingItems.isNotEmpty) {
        result.add(
          PurchaseTicketAggregate(ticket: agg.ticket, items: matchingItems),
        );
      }
    }
    return result;
  }

  String _periodLabel() {
    return switch (_periodFilter) {
      _HistoryPeriodFilter.day => 'Día',
      _HistoryPeriodFilter.week => 'Semana',
      _HistoryPeriodFilter.month => 'Mensual',
      _HistoryPeriodFilter.range =>
        '${DateFormatter.formatDate(_appliedRangeStart ?? _rangeStart)} - ${DateFormatter.formatDate(_appliedRangeEnd ?? _rangeEnd)}',
    };
  }

  String _periodCode() {
    return switch (_periodFilter) {
      _HistoryPeriodFilter.day => 'DAY',
      _HistoryPeriodFilter.week => 'WEEK',
      _HistoryPeriodFilter.month => 'MONTH',
      _HistoryPeriodFilter.range => 'RANGE',
    };
  }

  String _categoryLabel() {
    if (_selectedClassificationId == null) return 'Todas';
    for (final c in _classifications) {
      if (c.id == _selectedClassificationId) return c.name;
    }
    return 'Todas';
  }

  Future<void> _confirmCancelTicket(PurchaseTicketAggregate agg) async {
    final folio = agg.ticket.folio;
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
          'El documento $folio pasará a estado CANCELLED sin borrado físico, generando movimientos inversos en caja e inventario.',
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

    await ref
        .read(purchaseTicketsRepositoryProvider)
        .cancelPurchaseTicket(agg.ticket.id);
    ref.invalidate(paidPurchaseTicketsStreamProvider);
    ref.invalidate(recentPurchaseItemsStreamProvider);
    ref.invalidate(purchasesListStreamProvider);
    if (!mounted) return;
    _showToast('Documento $folio cancelado (reversión aplicada)');
  }

  Future<void> _openExportModal(
    List<PurchaseTicketAggregate> filtered,
    int totalSpentCents,
    int totalNetGrams,
    int totalShrinkageGrams,
  ) async {
    final config = await showModalBottomSheet<ExportPurchasesHistoryConfig>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExportPurchasesHistoryModal(
        periodLabel: _periodLabel(),
        categoryLabel: _categoryLabel(),
        recordCount: filtered.length,
        totalSpentCents: totalSpentCents,
      ),
    );
    if (config == null || !mounted) return;

    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
    final isPdf = config.format == PurchasesExportFormat.printablePdfHtml;
    final fileName =
        'historial_compras_$stamp.${config.format.extension}';

    final buffer = StringBuffer();
    if (isPdf) {
      buffer.writeln('<!DOCTYPE html><html lang="es"><head><meta charset="utf-8"><title>Historial de Compras</title></head><body>');
      buffer.writeln('<h1>MatApp — Historial de Compras (${_periodLabel()})</h1>');
      if (config.includeFinancialSummary) {
        buffer.writeln(
          '<p>Total gastado: ${NumberFormatter.formatCurrency(totalSpentCents / 100.0)} MXN | Material neto: ${NumberFormatter.formatWeight(totalNetGrams / 1000.0, 'kg')} | Merma: ${NumberFormatter.formatWeight(totalShrinkageGrams / 1000.0, 'kg')}</p>',
        );
      }
      buffer.writeln('<table border="1" cellspacing="0" cellpadding="6"><tr><th>Folio</th><th>Fecha</th><th>Material</th><th>Peso Neto (kg)</th>${config.includeSellerAndRate ? '<th>Vendedor</th><th>Tarifa/kg</th>' : ''}<th>Subtotal</th></tr>');
      for (final agg in filtered) {
        final dt = DateFormatter.formatDate(_parseTicketDateLocal(agg.ticket));
        for (final item in agg.items) {
          buffer.writeln(
            '<tr><td>${agg.ticket.folio}</td><td>$dt</td><td>${item.materialName}</td><td>${(item.netWeightGrams / 1000.0).toStringAsFixed(2)}</td>${config.includeSellerAndRate ? '<td>${agg.ticket.sellerName ?? 'Mostrador'}</td><td>${NumberFormatter.formatCurrency(item.pricePerKgCents / 100.0)}</td>' : ''}<td>${NumberFormatter.formatCurrency(item.lineTotalCents / 100.0)}</td></tr>',
          );
        }
      }
      buffer.writeln('</table></body></html>');
    } else {
      buffer.writeln(
        config.includeSellerAndRate
            ? 'Folio,Fecha,Vendedor,Material,PesoBrutoKg,MermaKg,PesoNetoKg,TarifaPorKg,Subtotal'
            : 'Folio,Fecha,Material,PesoBrutoKg,MermaKg,PesoNetoKg,Subtotal',
      );
      for (final agg in filtered) {
        final dt = DateFormatter.formatDate(_parseTicketDateLocal(agg.ticket));
        for (final item in agg.items) {
          final gross = (item.grossWeightGrams / 1000.0).toStringAsFixed(2);
          final shrink =
              (item.shrinkageWeightGrams / 1000.0).toStringAsFixed(2);
          final net = (item.netWeightGrams / 1000.0).toStringAsFixed(2);
          final rate = (item.pricePerKgCents / 100.0).toStringAsFixed(2);
          final total = (item.lineTotalCents / 100.0).toStringAsFixed(2);
          if (config.includeSellerAndRate) {
            buffer.writeln(
              '${agg.ticket.folio},$dt,"${agg.ticket.sellerName ?? 'Mostrador'}","${item.materialName}",$gross,$shrink,$net,$rate,$total',
            );
          } else {
            buffer.writeln(
              '${agg.ticket.folio},$dt,"${item.materialName}",$gross,$shrink,$net,$total',
            );
          }
        }
      }
    }

    final file = await ref.read(fileExportServiceProvider).saveText(
          fileName: fileName,
          content: buffer.toString(),
        );

    final sharedVia = switch (config.action) {
      PurchasesExportAction.download => 'DOWNLOAD',
      PurchasesExportAction.whatsapp => 'WHATSAPP',
      PurchasesExportAction.email => 'EMAIL',
    };

    await ref.read(purchaseTicketsRepositoryProvider).insertReportExport(
          ReportExportsCompanion.insert(
            id: UuidGenerator.v4(),
            format: isPdf ? 'PDF' : 'XLSX',
            periodType: _periodCode(),
            startDate: Value(
              _periodFilter == _HistoryPeriodFilter.range
                  ? (_appliedRangeStart ?? _rangeStart).toIso8601String()
                  : null,
            ),
            endDate: Value(
              _periodFilter == _HistoryPeriodFilter.range
                  ? (_appliedRangeEnd ?? _rangeEnd).toIso8601String()
                  : null,
            ),
            classificationFilter: Value(_categoryLabel()),
            includeFinancialSummary: Value(config.includeFinancialSummary),
            includeSellerAndRateDetail: Value(config.includeSellerAndRate),
            recordCount: Value(filtered.length),
            totalSpentCents: Value(totalSpentCents),
            fileName: fileName,
            filePath: file.path,
            sharedVia: Value(sharedVia),
            createdAt: now.toIso8601String(),
          ),
        );

    if (config.action != PurchasesExportAction.download) {
      await Clipboard.setData(ClipboardData(text: file.path));
    }

    if (!mounted) return;
    _showToast('Reporte guardado localmente: $fileName');
  }

  @override
  Widget build(BuildContext context) {
    final ticketsAsync = ref.watch(paidPurchaseTicketsStreamProvider);
    final allTickets =
        ticketsAsync.valueOrNull ?? const <PurchaseTicketAggregate>[];
    final filtered = _applyFilters(allTickets);

    final hasDetailFilter =
        _selectedClassificationId != null || _selectedMaterialId != null;

    int totalSpentCents = 0;
    int totalGrossGrams = 0;
    int totalShrinkageGrams = 0;
    int totalNetGrams = 0;

    for (final agg in filtered) {
      if (hasDetailFilter) {
        for (final item in agg.items) {
          totalSpentCents += item.lineTotalCents;
          totalGrossGrams += item.grossWeightGrams;
          totalShrinkageGrams += item.shrinkageWeightGrams;
          totalNetGrams += item.netWeightGrams;
        }
      } else {
        totalSpentCents += agg.ticket.totalPaidCents > 0
            ? agg.ticket.totalPaidCents
            : agg.ticket.totalPayableCents;
        for (final item in agg.items) {
          totalGrossGrams += item.grossWeightGrams;
          totalShrinkageGrams += item.shrinkageWeightGrams;
          totalNetGrams += item.netWeightGrams;
        }
      }
    }

    final shrinkagePct = totalGrossGrams > 0
        ? (totalShrinkageGrams / totalGrossGrams) * 100.0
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
                // ── TopAppBar (Homologado Inicio) ──────────────────────────
                OperatorHeader(
                  operatorName: 'Alex Harrison',
                  operatorRole: 'Comprador • Caja Principal',
                  onNotificationTap: () {
                    _showToast(
                      '${filtered.length} documentos en ${_periodLabel()}',
                    );
                  },
                ),

                // ── Contenido principal desplazable ────────────────────────
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.brandDarkSurface,
                    backgroundColor: AppColors.brandYellow,
                    onRefresh: () async {
                      ref.invalidate(paidPurchaseTicketsStreamProvider);
                      await _loadFilterCatalogs();
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 130),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Título y Acciones (Exportar + Refresh)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                        color: Color(0xFF141E38),
                                        letterSpacing: -0.3,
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
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: () => _openExportModal(
                                      filtered,
                                      totalSpentCents,
                                      totalNetGrams,
                                      totalShrinkageGrams,
                                    ),
                                    child: Container(
                                      height: 40,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF4B23E),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: const Color(0xFFE5E0D5),
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.download_rounded,
                                            size: 18,
                                            color: Color(0xFF141E38),
                                          ),
                                          SizedBox(width: 6),
                                          Text(
                                            'Exportar',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF141E38),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () async {
                                      ref.invalidate(
                                        paidPurchaseTicketsStreamProvider,
                                      );
                                      await _loadFilterCatalogs();
                                      if (mounted) {
                                        _showToast('Historial actualizado');
                                      }
                                    },
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: const Color(0xFFE5E0D5),
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.refresh_rounded,
                                        size: 20,
                                        color: Color(0xFF141E38),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // 2. Hero Summary Card (Midnight Navy #141E38)
                          _buildHeroSummaryCard(
                            totalSpentCents: totalSpentCents,
                            totalNetGrams: totalNetGrams,
                            totalShrinkageGrams: totalShrinkageGrams,
                            shrinkagePct: shrinkagePct,
                          ),
                          const SizedBox(height: 16),

                          // 3. Period Segmented Pills (Día, Semana, Mensual, Rango)
                          _buildPeriodSelector(),

                          if (_periodFilter == _HistoryPeriodFilter.range) ...[
                            const SizedBox(height: 10),
                            _buildRangeSelectorControls(),
                          ],
                          const SizedBox(height: 12),

                          // 4. Category Chips
                          _buildCategoryChips(),
                          const SizedBox(height: 10),

                          // 5. Material Horizontal Chips
                          _buildMaterialChips(),
                          const SizedBox(height: 16),

                          // 6. Purchase Records List (Documento + Detalle)
                          if (ticketsAsync.isLoading && allTickets.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 40),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.brandYellow,
                                ),
                              ),
                            )
                          else if (filtered.isEmpty)
                            _buildEmptyState()
                          else
                            ...filtered.map(
                              (agg) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _buildDocumentCard(agg),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            if (_toastMessage != null)
              Positioned(
                top: 12,
                left: 20,
                right: 20,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141E38),
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: const [AppShadows.soft],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: Color(0xFFF4B23E),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            _toastMessage!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: FloatingAmberBottomNav(
        currentIndex: 0,
        onTabSelected: (index) {
          Navigator.of(context).pop();
          widget.onNavigateTab?.call(index);
        },
        onAddPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => NewPurchaseScreen(
                onNavigateTab: widget.onNavigateTab,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroSummaryCard({
    required int totalSpentCents,
    required int totalNetGrams,
    required int totalShrinkageGrams,
    required double shrinkagePct,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141E38),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF141E38).withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -36,
            top: -36,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF4B23E).withValues(alpha: 0.10),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'TOTAL GASTADO',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Resumen del período',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF4B23E),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      NumberFormatter.formatCurrency(totalSpentCents / 100.0),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'MXN',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF4B23E),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.only(top: 14),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'MATERIAL NETO',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: Colors.white.withValues(alpha: 0.6),
                              ),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                NumberFormatter.formatWeight(
                                  totalNetGrams / 1000.0,
                                  'kg',
                                ),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF4ADE80),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'MERMA (${shrinkagePct.toStringAsFixed(1)}%)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: Colors.white.withValues(alpha: 0.6),
                              ),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                NumberFormatter.formatWeight(
                                  totalShrinkageGrams / 1000.0,
                                  'kg',
                                ),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFF4B23E),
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
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    Widget buildPill(_HistoryPeriodFilter filter, String label, {IconData? icon}) {
      final selected = _periodFilter == filter;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _periodFilter = filter),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFF4B23E) : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 15,
                    color: selected
                        ? const Color(0xFF141E38)
                        : const Color(0xFF64748B),
                  ),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w600,
                        color: selected
                            ? const Color(0xFF141E38)
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE5E0D5)),
      ),
      child: Row(
        children: [
          buildPill(_HistoryPeriodFilter.day, 'Día'),
          buildPill(_HistoryPeriodFilter.week, 'Semana'),
          buildPill(_HistoryPeriodFilter.month, 'Mensual'),
          buildPill(
            _HistoryPeriodFilter.range,
            'Rango',
            icon: Icons.date_range_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildRangeSelectorControls() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _pickDate(isStart: true),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E0D5)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'FECHA INICIO',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              DateFormatter.formatDate(_rangeStart),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF141E38),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.calendar_today_rounded,
                        size: 17,
                        color: Color(0xFF64748B),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: () => _pickDate(isStart: false),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E0D5)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'FECHA FIN',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              DateFormatter.formatDate(_rangeEnd),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF141E38),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.calendar_today_rounded,
                        size: 17,
                        color: Color(0xFF64748B),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _rangeStart =
                        DateTime.now().subtract(const Duration(days: 7));
                    _rangeEnd = DateTime.now();
                    _appliedRangeStart = null;
                    _appliedRangeEnd = null;
                  });
                },
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF141E38),
                  side: const BorderSide(color: Color(0xFFE5E0D5)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Limpiar',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _appliedRangeStart = _rangeStart;
                    _appliedRangeEnd = _rangeEnd;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF4B23E),
                  foregroundColor: const Color(0xFF141E38),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Aplicar',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildChip(
            label: 'Todas las categorías',
            selected: _selectedClassificationId == null,
            isPill: true,
            onTap: () => setState(() => _selectedClassificationId = null),
          ),
          ..._classifications.map(
            (c) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _buildChip(
                label: c.name,
                selected: _selectedClassificationId == c.id,
                isPill: true,
                onTap: () => setState(() => _selectedClassificationId = c.id),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialChips() {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildChip(
            label: 'Todos',
            selected: _selectedMaterialId == null,
            showCheck: true,
            isPill: false,
            onTap: () => setState(() => _selectedMaterialId = null),
          ),
          ..._materials.map(
            (m) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _buildChip(
                label: m.name,
                selected: _selectedMaterialId == m.id,
                showCheck: true,
                isPill: false,
                onTap: () => setState(() => _selectedMaterialId = m.id),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required bool selected,
    required bool isPill,
    required VoidCallback onTap,
    bool showCheck = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: isPill ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF141E38) : Colors.white,
          borderRadius: BorderRadius.circular(isPill ? 999 : 12),
          border: selected ? null : Border.all(color: const Color(0xFFE5E0D5)),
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
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected
                    ? Colors.white
                    : (isPill
                        ? const Color(0xFF64748B)
                        : const Color(0xFF141E38)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E0D5)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 36,
            color: Color(0xFF64748B),
          ),
          const SizedBox(height: 10),
          Text(
            'Sin registros en "${_periodLabel()}"',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Color(0xFF141E38),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Ajusta el filtro de período, categoría o material, o registra una nueva compra.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentCard(PurchaseTicketAggregate agg) {
    final ticket = agg.ticket;
    final dateLocal = _parseTicketDateLocal(ticket);
    final totalPaidCents = ticket.totalPaidCents > 0
        ? ticket.totalPaidCents
        : ticket.totalPayableCents;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E0D5)),
        boxShadow: const [AppShadows.soft],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado del documento (Folio, Fecha, Total Pagado, Eliminar/Cancelar)
          Container(
            padding: const EdgeInsets.only(bottom: 12),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFE5E0D5)),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF141E38),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Docto. #${ticket.folio}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            DateFormatter.formatDate(dateLocal),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Total pagado',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                NumberFormatter.formatCurrency(
                                  totalPaidCents / 100.0,
                                ),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF141E38),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'MXN',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                      if (ticket.sellerName != null &&
                          ticket.sellerName!.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.person_outline_rounded,
                              size: 14,
                              color: Color(0xFF64748B),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                ticket.sellerName!.trim(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => _confirmCancelTicket(agg),
                  borderRadius: BorderRadius.circular(10),
                  child: const SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Sub-encabezado del detalle
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'DETALLE DE MATERIALES',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: Color(0xFF64748B),
                  ),
                ),
                Text(
                  'PRECIO NETO',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // Contenedor de renglones (`purchase_ticket_items`)
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF8F7F2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: agg.items.asMap().entries.map((entry) {
                final idx = entry.key;
                final item = entry.value;
                final isFerrous = (item.classificationName ?? '')
                        .toLowerCase()
                        .contains('ferroso') &&
                    !(item.classificationName ?? '')
                        .toLowerCase()
                        .contains('no ferroso');

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: idx == 0
                      ? null
                      : const BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Color(0xFFE5E0D5)),
                          ),
                        ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isFerrous
                              ? const Color(0xFF141E38).withValues(alpha: 0.1)
                              : const Color(0xFFFFF4E0),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isFerrous
                                ? const Color(0xFF141E38)
                                    .withValues(alpha: 0.2)
                                : const Color(0xFFF4B23E)
                                    .withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          NumberFormatter.formatWeight(
                            item.netWeightGrams / 1000.0,
                            'kg',
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: isFerrous
                                ? const Color(0xFF141E38)
                                : const Color(0xFFB45309),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.materialName.isNotEmpty
                              ? item.materialName
                              : (item.materialCode ?? 'Material'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF141E38),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        NumberFormatter.formatCurrency(
                          item.lineTotalCents / 100.0,
                        ),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF006E28),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
