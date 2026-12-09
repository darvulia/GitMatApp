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
import '../../domain/entities/cash_register_models.dart';
import '../widgets/finance_modals.dart';

enum _FinanceFilterTab { all, inflows, purchases, expenses }

/// Pantalla de Control de Finanzas y Caja Única (`cash_register`, `cash_movements`, `cash_cuts` MVP v1.0).
/// 100% Offline-First, precisión entera en centavos (`rounding = none`), una sola caja lógica y corte manual diario.
class FinanceControlScreen extends ConsumerStatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const FinanceControlScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  ConsumerState<FinanceControlScreen> createState() =>
      _FinanceControlScreenState();
}

class _FinanceControlScreenState extends ConsumerState<FinanceControlScreen> {
  static const String _openingBalanceKey = 'mvp_cash_opening_balance_cents_v1';
  static const String _manualMovementsKey = 'mvp_cash_manual_movements_v1';
  static const String _cashCutsKey = 'mvp_cash_cuts_history_v1';

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  _FinanceFilterTab _activeFilter = _FinanceFilterTab.all;

  int _openingBalanceCents = 2000000; // $20,000.00 MXN
  List<CashMovementRecord> _manualMovements = const [];
  List<CashCutRecord> _cashCuts = const [];

  String? _toastMessage;
  Timer? _toastTimer;

  @override
  void initState() {
    super.initState();
    _loadLocalFinanceState();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLocalFinanceState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedOpening = prefs.getInt(_openingBalanceKey);
    final savedMovements = prefs.getString(_manualMovementsKey);
    final savedCuts = prefs.getString(_cashCutsKey);

    List<CashMovementRecord> loadedMovements;
    if (savedMovements != null && savedMovements.isNotEmpty) {
      final decoded = jsonDecode(savedMovements) as List<dynamic>;
      loadedMovements = decoded
          .map((e) => CashMovementRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      final now = DateTime.now();
      loadedMovements = [
        CashMovementRecord(
          id: 'mov-seed-inflow',
          folio: 'MOV-002',
          direction: CashMovementDirection.inflow,
          amountCents: 1500000, // $15,000.00
          paymentMethod: CashPaymentMethod.cash,
          category: 'Remesa / Refuerzo',
          title: 'Inyección Liquidez - Fondo Operativo',
          description: 'Refuerzo de efectivo para compras del día',
          referenceType: 'MANUAL_INFLOW',
          createdAt: DateTime(now.year, now.month, now.day, 9, 45),
        ),
        CashMovementRecord(
          id: 'mov-seed-expense',
          folio: 'MOV-001',
          direction: CashMovementDirection.outflow,
          amountCents: 65000, // $650.00
          paymentMethod: CashPaymentMethod.cash,
          category: 'Flete / Combustible',
          title: 'Combustible Camioneta Flete',
          description: 'Vale de Combustible #042 • Recolección',
          referenceType: 'MANUAL_EXPENSE',
          createdAt: DateTime(now.year, now.month, now.day, 8, 50),
        ),
      ];
      await prefs.setString(
        _manualMovementsKey,
        jsonEncode(loadedMovements.map((e) => e.toJson()).toList()),
      );
    }

    List<CashCutRecord> loadedCuts = const [];
    if (savedCuts != null && savedCuts.isNotEmpty) {
      final decoded = jsonDecode(savedCuts) as List<dynamic>;
      loadedCuts = decoded
          .map((e) => CashCutRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    if (!mounted) return;
    setState(() {
      _openingBalanceCents = savedOpening ?? 2000000;
      _manualMovements = loadedMovements;
      _cashCuts = loadedCuts;
    });
  }

  Future<void> _saveOpeningBalance(int newCents) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_openingBalanceKey, newCents);
    if (!mounted) return;
    setState(() => _openingBalanceCents = newCents);
  }

  Future<void> _saveManualMovements(List<CashMovementRecord> updated) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _manualMovementsKey,
      jsonEncode(updated.map((e) => e.toJson()).toList()),
    );
    if (!mounted) return;
    setState(() => _manualMovements = updated);
  }

  Future<void> _saveCashCuts(List<CashCutRecord> updated) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _cashCutsKey,
      jsonEncode(updated.map((e) => e.toJson()).toList()),
    );
    if (!mounted) return;
    setState(() => _cashCuts = updated);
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

  Future<void> _openMovementModal(CashMovementDirection initialDirection) async {
    final result = await showModalBottomSheet<NewCashMovementResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CashMovementFormModal(initialDirection: initialDirection),
    );
    if (result == null) return;

    final now = DateTime.now();
    final seq = (_manualMovements.length + 1).toString().padLeft(3, '0');
    final record = CashMovementRecord(
      id: 'mov-${now.microsecondsSinceEpoch}',
      folio: 'MOV-$seq',
      direction: result.direction,
      amountCents: result.amountCents,
      paymentMethod: result.paymentMethod,
      category: result.category,
      title: result.title,
      description: result.description,
      referenceType: result.direction == CashMovementDirection.inflow
          ? 'MANUAL_INFLOW'
          : 'MANUAL_EXPENSE',
      createdAt: now,
    );

    await _saveManualMovements([record, ..._manualMovements]);
    _showToast(
      result.direction == CashMovementDirection.inflow
          ? 'Ingreso ${NumberFormatter.formatCurrency(result.amountCents / 100.0)} registrado en Caja Única'
          : 'Gasto ${NumberFormatter.formatCurrency(result.amountCents / 100.0)} registrado en Caja Única',
    );
  }

  Future<void> _openOpeningBalanceDialog() async {
    final controller = TextEditingController(
      text: (_openingBalanceCents / 100.0).toStringAsFixed(2),
    );
    final newCents = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfacePure,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Fondo Inicial de Caja Única',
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
              'Captura el saldo de apertura de la caja única (MXN exacto a 2 decimales):',
              style: TextStyle(fontSize: 12, color: AppColors.brandMuted),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.brandDarkSurface,
              ),
              decoration: InputDecoration(
                prefixText: '\$ ',
                filled: true,
                fillColor: const Color(0xFFFFFBF3),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFFDE68A)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandDarkSurface,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final parsed = double.tryParse(
                    controller.text.trim().replaceAll(',', '.'),
                  ) ??
                  -1;
              if (parsed >= 0) {
                Navigator.of(ctx).pop((parsed * 100).round());
              }
            },
            child: const Text('Guardar Fondo'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (newCents == null) return;
    await _saveOpeningBalance(newCents);
    _showToast(
      'Fondo inicial actualizado a ${NumberFormatter.formatCurrency(newCents / 100.0)}',
    );
  }

  Future<void> _openCashCutModal({
    required int totalInflowsCents,
    required int totalOutflowsCents,
    required int expectedBalanceCents,
  }) async {
    final now = DateTime.now();
    final nextFolio =
        CashRegisterDomain.generateCutFolio(now, _cashCuts.length + 1);
    final newCut = await showModalBottomSheet<CashCutRecord>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CashCutArqueoModal(
        nextFolio: nextFolio,
        openingBalanceCents: _openingBalanceCents,
        totalInflowsCents: totalInflowsCents,
        totalOutflowsCents: totalOutflowsCents,
        expectedBalanceCents: expectedBalanceCents,
        recentCuts: _cashCuts,
      ),
    );
    if (newCut == null) return;

    await _saveCashCuts([newCut, ..._cashCuts]);
    _showToast('Corte ${newCut.folio} registrado (Diff: ${NumberFormatter.formatCurrency(newCut.differenceCents / 100.0)})');
  }

  Future<void> _exportFinancialReport({
    required int totalInflowsCents,
    required int totalOutflowsCents,
    required int expectedBalanceCents,
    required List<CashMovementRecord> movements,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final reportsDir = Directory(p.join(docsDir.path, 'reports'));
    if (!reportsDir.existsSync()) {
      await reportsDir.create(recursive: true);
    }
    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';

    final rows = movements.map((m) {
      final sign = m.direction == CashMovementDirection.inflow ? '+' : '-';
      return '<tr>'
          '<td>${m.folio}</td>'
          '<td>${m.category}</td>'
          '<td>${m.title}</td>'
          '<td>${m.paymentMethod.displayName}</td>'
          '<td style="text-align:right">$sign${NumberFormatter.formatCurrency(m.amountCents / 100.0)}</td>'
          '</tr>';
    }).join('\n');

    final html = '''<!DOCTYPE html>
<html lang="es"><head><meta charset="utf-8" /><title>Reporte Financiero Caja Única</title>
<style>body{font-family:sans-serif;color:#141E38;padding:24px;}table{width:100%;border-collapse:collapse;margin-top:14px;}th,td{border:1px solid #EFE9DC;padding:8px;font-size:13px;text-align:left;}th{background:#FFF8ED;}</style></head>
<body>
<h1>Reporte Financiero — Caja Única</h1>
<p><strong>Fecha:</strong> ${DateFormatter.formatDate(now)} ${DateFormatter.formatTime12h(now)}<br/>
<strong>Fondo Inicial:</strong> ${NumberFormatter.formatCurrency(_openingBalanceCents / 100.0)} |
<strong>Ingresos:</strong> +${NumberFormatter.formatCurrency(totalInflowsCents / 100.0)} |
<strong>Egresos:</strong> -${NumberFormatter.formatCurrency(totalOutflowsCents / 100.0)} |
<strong>Saldo Esperado:</strong> ${NumberFormatter.formatCurrency(expectedBalanceCents / 100.0)}</p>
<table><thead><tr><th>Folio</th><th>Categoría</th><th>Concepto</th><th>Método</th><th>Importe</th></tr></thead>
<tbody>$rows</tbody></table></body></html>''';

    final filePath = p.join(reportsDir.path, 'reporte_finanzas_$stamp.html');
    await File(filePath).writeAsString(html);
    _showToast('Reporte financiero exportado localmente');
  }

  @override
  Widget build(BuildContext context) {
    final purchasesAsync = ref.watch(purchasesListStreamProvider);
    final purchases = purchasesAsync.valueOrNull ?? const <PurchaseItem>[];

    // Convertir compras pagadas (PAID) en egresos OUTFLOW vinculados sin duplicar
    final purchaseMovements = purchases.asMap().entries.map((entry) {
      final idx = entry.key;
      final item = entry.value;
      final cents = (item.totalCost * 100).round();
      final folio = 'CMP-${(purchases.length - idx).toString().padLeft(3, '0')}';
      return CashMovementRecord(
        id: 'pur-${item.id}',
        folio: folio,
        direction: CashMovementDirection.outflow,
        amountCents: cents > 0 ? cents : 1,
        paymentMethod: CashPaymentMethod.cash,
        category: 'Compra Metal',
        title: 'Compra ${item.materialType.displayName}',
        description:
            '${item.supplierName ?? 'Vendedor general'} • ${NumberFormatter.formatNumber(item.netQuantity)} kg • ${NumberFormatter.formatCurrency(item.unitPrice)}/kg',
        referenceType: 'PURCHASE_TICKET',
        referenceId: item.id?.toString(),
        createdAt: item.createdAt ?? item.purchaseDate,
      );
    }).toList();

    final allMovements = <CashMovementRecord>[
      ...purchaseMovements,
      ..._manualMovements,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final int totalInflowsCents = allMovements
        .where((m) => m.direction == CashMovementDirection.inflow)
        .fold<int>(0, (sum, m) => sum + m.amountCents);
    final int totalOutflowsCents = allMovements
        .where((m) => m.direction == CashMovementDirection.outflow)
        .fold<int>(0, (sum, m) => sum + m.amountCents);
    final int purchasesOutflowCents = purchaseMovements.fold<int>(
      0,
      (sum, m) => sum + m.amountCents,
    );
    final int totalMetalGrams = purchases.fold<int>(
      0,
      (sum, p) => sum + (p.netQuantity * 1000).round(),
    );

    final int expectedBalanceCents = CashRegisterDomain.computeExpectedBalanceCents(
      openingBalanceCents: _openingBalanceCents,
      totalInflowsCents: totalInflowsCents,
      totalOutflowsCents: totalOutflowsCents,
    );

    final int wholePesos = expectedBalanceCents ~/ 100;
    final int remainderCents = expectedBalanceCents.abs() % 100;
    final formattedWhole = NumberFormatter.formatNumber(wholePesos.toDouble());
    final formattedCents = remainderCents.toString().padLeft(2, '0');

    final lastCut = _cashCuts.isNotEmpty ? _cashCuts.first : null;
    final lastDiffCents = lastCut?.differenceCents ?? 0;

    final query = _searchQuery.toLowerCase().trim();
    final filteredMovements = allMovements.where((m) {
      final matchesFilter = switch (_activeFilter) {
        _FinanceFilterTab.all => true,
        _FinanceFilterTab.inflows =>
          m.direction == CashMovementDirection.inflow,
        _FinanceFilterTab.purchases => m.isPurchaseOutflow,
        _FinanceFilterTab.expenses =>
          m.direction == CashMovementDirection.outflow && !m.isPurchaseOutflow,
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return m.folio.toLowerCase().contains(query) ||
          m.title.toLowerCase().contains(query) ||
          m.category.toLowerCase().contains(query) ||
          m.description.toLowerCase().contains(query);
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
                // ── TopBar Fija Homologada (sin selector de múltiples cajas/turnos)
                OperatorHeader(
                  operatorName: 'Alex Harrison',
                  operatorRole: 'Comprador • Caja Principal',
                  onNotificationTap: () => _openCashCutModal(
                    totalInflowsCents: totalInflowsCents,
                    totalOutflowsCents: totalOutflowsCents,
                    expectedBalanceCents: expectedBalanceCents,
                  ),
                ),

                // ── Contenido Desplazable de Control de Finanzas ────────────
                Expanded(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 126),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Subheader & Status Badge (Caja Única Abierta)
                        Row(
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
                                  horizontal: 11,
                                  vertical: 6,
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
                                        color: Color(0xFF10B981),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Flexible(
                                      child: Text(
                                        'Caja Única Abierta',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF065F46),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 2. Page Title & Primary Action (+ Movimiento)
                        Row(
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Control de Finanzas',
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
                                    'Balance en efectivo, arqueo y flujo del día',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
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
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () => _openMovementModal(
                                CashMovementDirection.inflow,
                              ),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text(
                                'Movimiento',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // 3. Hero Balance Card (Deep Navy #141E38)
                        _buildHeroBalanceCard(
                          formattedWhole: formattedWhole,
                          formattedCents: formattedCents,
                          totalInflowsCents: totalInflowsCents,
                          totalOutflowsCents: totalOutflowsCents,
                          lastDiffCents: lastDiffCents,
                        ),
                        const SizedBox(height: 12),

                        // 4. 3 Metrics KPI Cards
                        Row(
                          children: [
                            Expanded(
                              child: _buildKpiCard(
                                label: 'Saldo Disp.',
                                value: _formatCompactMxn(expectedBalanceCents),
                                badgeText:
                                    '+${_formatCompactMxn(totalInflowsCents)}',
                                badgeBg: const Color(0xFFD1FAE5),
                                badgeTextColor: const Color(0xFF065F46),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildKpiCard(
                                label: 'Compras Metal',
                                value: _formatCompactMxn(purchasesOutflowCents),
                                badgeText:
                                    '${NumberFormatter.formatNumber(totalMetalGrams / 1000.0)} kg',
                                badgeBg: AppColors.scaffoldBackground,
                                badgeTextColor: AppColors.brandMuted,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildKpiCard(
                                label: 'Cortes Caja',
                                value: '${_cashCuts.length}',
                                valueColor: const Color(0xFF047857),
                                badgeText:
                                    lastCut != null ? lastCut.folio.split('-').last : 'Manual',
                                badgeBg: const Color(0xFFFEF3C7),
                                badgeTextColor: const Color(0xFF78350F),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 5. Main Action Banner: Corte de Caja y Arqueo
                        GestureDetector(
                          onTap: () => _openCashCutModal(
                            totalInflowsCents: totalInflowsCents,
                            totalOutflowsCents: totalOutflowsCents,
                            expectedBalanceCents: expectedBalanceCents,
                          ),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.brandYellow,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: const [AppShadows.soft],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.brandDarkSurface,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.point_of_sale_rounded,
                                      size: 21,
                                      color: AppColors.brandYellow,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Corte de Caja y Arqueo',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.brandDarkSurface,
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        'Cierre manual diario y balance de efectivo',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xCC141E38),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 21,
                                  color: AppColors.brandDarkSurface,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // 6. Fast Action Cards (Ingreso, Gasto, Fondo Inicial)
                        Row(
                          children: [
                            Expanded(
                              child: _buildQuickActionCard(
                                icon: Icons.add_circle_outline_rounded,
                                iconBg: const Color(0xFFECFDF5),
                                iconColor: const Color(0xFF047857),
                                iconBorder: const Color(0xFFA7F3D0),
                                title: 'Registrar Ingreso',
                                subtitle: '+ Remesa / Refuerzo',
                                subtitleColor: const Color(0xFF047857),
                                onTap: () => _openMovementModal(
                                  CashMovementDirection.inflow,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildQuickActionCard(
                                icon: Icons.remove_circle_outline_rounded,
                                iconBg: const Color(0xFFFFFBEB),
                                iconColor: AppColors.brandYellowDeep,
                                iconBorder: const Color(0xFFFDE68A),
                                title: 'Registrar Gasto',
                                subtitle: '- Fletes / Gasto Op.',
                                subtitleColor: AppColors.brandMuted,
                                onTap: () => _openMovementModal(
                                  CashMovementDirection.outflow,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: _openOpeningBalanceDialog,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surfacePure,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.borderWarm),
                              boxShadow: const [AppShadows.soft],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: AppColors.scaffoldBackground,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppColors.borderWarm,
                                    ),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.key_rounded,
                                      size: 18,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Apertura / Fondo de Caja',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.brandDarkSurface,
                                        ),
                                      ),
                                      Text(
                                        'Configurado: ${NumberFormatter.formatCurrency(_openingBalanceCents / 100.0)} MXN',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.brandMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.tune_rounded,
                                  size: 18,
                                  color: AppColors.brandMuted,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 7. Buscador
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfacePure,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.borderWarm),
                            boxShadow: const [AppShadows.soft],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => setState(() => _searchQuery = v),
                            style: const TextStyle(
                              fontSize: 13,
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
                              hintText: 'Buscar movimiento, folio o concepto...',
                              hintStyle: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.brandMuted,
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                size: 20,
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
                                        size: 18,
                                        color: AppColors.brandMuted,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // 8. Filter Chips
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterChip(
                                label: 'Todos (${allMovements.length})',
                                selected: _activeFilter == _FinanceFilterTab.all,
                                onTap: () => setState(
                                  () => _activeFilter = _FinanceFilterTab.all,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                label: 'Ingresos (+)',
                                selected:
                                    _activeFilter == _FinanceFilterTab.inflows,
                                onTap: () => setState(
                                  () =>
                                      _activeFilter = _FinanceFilterTab.inflows,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                label: 'Compras Metal (-)',
                                selected: _activeFilter ==
                                    _FinanceFilterTab.purchases,
                                onTap: () => setState(
                                  () => _activeFilter =
                                      _FinanceFilterTab.purchases,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                label: 'Gastos Op. (-)',
                                selected:
                                    _activeFilter == _FinanceFilterTab.expenses,
                                onTap: () => setState(
                                  () => _activeFilter =
                                      _FinanceFilterTab.expenses,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 9. Movements List
                        if (filteredMovements.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: 24,
                              horizontal: 16,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfacePure,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.borderWarm),
                            ),
                            child: const Text(
                              'No hay movimientos que coincidan con el filtro.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.brandMuted,
                              ),
                            ),
                          )
                        else
                          ...filteredMovements.map(
                            (m) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildMovementCard(m),
                            ),
                          ),

                        // 10. Report Generation Button (100% Offline)
                        const SizedBox(height: 4),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.surfacePure,
                              foregroundColor: AppColors.brandDarkSurface,
                              side: const BorderSide(
                                color: AppColors.borderWarm,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => _exportFinancialReport(
                              totalInflowsCents: totalInflowsCents,
                              totalOutflowsCents: totalOutflowsCents,
                              expectedBalanceCents: expectedBalanceCents,
                              movements: allMovements,
                            ),
                            icon: const Icon(
                              Icons.picture_as_pdf_outlined,
                              size: 18,
                              color: AppColors.brandYellowDeep,
                            ),
                            label: const Text(
                              'Generar Reporte Financiero Local',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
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

  Widget _buildHeroBalanceCard({
    required String formattedWhole,
    required String formattedCents,
    required int totalInflowsCents,
    required int totalOutflowsCents,
    required int lastDiffCents,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.brandDarkSurface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [AppShadows.cardDark],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              right: -32,
              top: -32,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.brandYellow.withValues(alpha: 0.14),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF34D399),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'CAJA ÚNICA PRINCIPAL',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFFDE68A),
                                letterSpacing: 0.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'Exacto 2d • Sin redondeo',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Colors.white.withValues(alpha: 0.72),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'SALDO DISPONIBLE EN EFECTIVO',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withValues(alpha: 0.72),
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '\$$formattedWhole',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          '.$formattedCents',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: AppColors.brandYellow,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'MXN',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandYellow,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.10),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildBreakdownItem(
                            label: 'Fondo Inicial',
                            value: NumberFormatter.formatCurrency(
                              _openingBalanceCents / 100.0,
                            ),
                            color: Colors.white,
                          ),
                        ),
                        Expanded(
                          child: _buildBreakdownItem(
                            label: 'Ingresos (+)',
                            value:
                                '+${NumberFormatter.formatCurrency(totalInflowsCents / 100.0)}',
                            color: const Color(0xFF6EE7B7),
                          ),
                        ),
                        Expanded(
                          child: _buildBreakdownItem(
                            label: 'Compras/Egr (-)',
                            value:
                                '-${NumberFormatter.formatCurrency(totalOutflowsCents / 100.0)}',
                            color: const Color(0xFFFCD34D),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Divider(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 15,
                            color: Color(0xFF34D399),
                          ),
                          SizedBox(width: 5),
                          Text(
                            'Cuadrada al centavo',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF34D399),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color:
                                const Color(0xFF34D399).withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          'Diff: ${NumberFormatter.formatCurrency(lastDiffCents / 100.0)}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF6EE7B7),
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

  Widget _buildBreakdownItem({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: Colors.white.withValues(alpha: 0.72),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCard({
    required String label,
    required String value,
    Color? valueColor,
    required String badgeText,
    required Color badgeBg,
    required Color badgeTextColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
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
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppColors.brandMuted,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: valueColor ?? AppColors.brandDarkSurface,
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

  Widget _buildQuickActionCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required Color iconBorder,
    required String title,
    required String subtitle,
    required Color subtitleColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfacePure,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderWarm),
          boxShadow: const [AppShadows.soft],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: iconBorder),
              ),
              child: Center(child: Icon(icon, size: 19, color: iconColor)),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.brandDarkSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: subtitleColor,
              ),
            ),
          ],
        ),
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
          ),
          boxShadow: const [AppShadows.soft],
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

  Widget _buildMovementCard(CashMovementRecord m) {
    final isInflow = m.direction == CashMovementDirection.inflow;
    final isPurchase = m.isPurchaseOutflow;
    final Color badgeBg = isInflow
        ? const Color(0xFFECFDF5)
        : isPurchase
            ? const Color(0xFFFFFBEB)
            : const Color(0xFFF1F5F9);
    final Color badgeBorder = isInflow
        ? const Color(0xFFA7F3D0)
        : isPurchase
            ? const Color(0xFFFDE68A)
            : const Color(0xFFCBD5E1);
    final Color badgeText = isInflow
        ? const Color(0xFF065F46)
        : isPurchase
            ? const Color(0xFF92400E)
            : const Color(0xFF334155);
    final Color amountColor = isInflow
        ? const Color(0xFF047857)
        : isPurchase
            ? const Color(0xFFDC2626)
            : AppColors.brandDarkSurface;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderWarm),
        boxShadow: const [AppShadows.soft],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandDarkSurface.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        m.folio,
                        style: const TextStyle(
                          fontSize: 10.5,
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
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: badgeBorder),
                      ),
                      child: Text(
                        m.category,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: badgeText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${isInflow ? '+' : '-'}${NumberFormatter.formatCurrency(m.amountCents / 100.0)}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: amountColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            m.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: AppColors.brandDarkSurface,
            ),
          ),
          if (m.description.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              '${m.description} • ${DateFormatter.formatTime12h(m.createdAt)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.brandMuted,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderWarm),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FECHA Y HORA',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${DateFormatter.formatDate(m.createdAt)} • ${DateFormatter.formatTime12h(m.createdAt)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandDarkSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'MÉTODO DE PAGO',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        m.paymentMethod.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: isInflow
                              ? const Color(0xFF047857)
                              : AppColors.brandYellowDeep,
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
    );
  }

  String _formatCompactMxn(int cents) {
    final mxn = cents / 100.0;
    if (mxn.abs() >= 1000000) {
      return '\$${(mxn / 1000000).toStringAsFixed(2)}M';
    }
    if (mxn.abs() >= 1000) {
      return '\$${(mxn / 1000).toStringAsFixed(1)}k';
    }
    return NumberFormatter.formatCurrency(mxn);
  }
}
