import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../domain/entities/cash_register_models.dart';

/// Resultado de registro de movimiento manual en caja única (`INFLOW` o `OUTFLOW`).
class NewCashMovementResult {
  final CashMovementDirection direction;
  final int amountCents;
  final CashPaymentMethod paymentMethod;
  final String category;
  final String title;
  final String description;

  const NewCashMovementResult({
    required this.direction,
    required this.amountCents,
    required this.paymentMethod,
    required this.category,
    required this.title,
    required this.description,
  });
}

/// Modal para registrar un ingreso (`INFLOW`) o gasto operativo (`OUTFLOW`) en la caja única.
class CashMovementFormModal extends StatefulWidget {
  final CashMovementDirection initialDirection;

  const CashMovementFormModal({
    super.key,
    required this.initialDirection,
  });

  @override
  State<CashMovementFormModal> createState() => _CashMovementFormModalState();
}

class _CashMovementFormModalState extends State<CashMovementFormModal> {
  static const List<String> _inflowCategories = [
    'Remesa / Refuerzo',
    'Cobro Fundición',
    'Ingreso Diverso',
  ];
  static const List<String> _outflowCategories = [
    'Flete / Combustible',
    'Gasto Operativo',
    'Mantenimiento Patio',
    'Insumos / Costales',
  ];

  late CashMovementDirection _direction;
  CashPaymentMethod _paymentMethod = CashPaymentMethod.cash;
  late String _category;

  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _direction = widget.initialDirection;
    _category = _direction == CashMovementDirection.inflow
        ? _inflowCategories.first
        : _outflowCategories.first;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  List<String> get _availableCategories =>
      _direction == CashMovementDirection.inflow
          ? _inflowCategories
          : _outflowCategories;

  void _submit() {
    final parsed = double.tryParse(
          _amountController.text.trim().replaceAll(',', '.'),
        ) ??
        0.0;
    final amountCents = (parsed * 100).round();
    final title = _titleController.text.trim();

    if (!CashRegisterDomain.isValidMovementAmountCents(amountCents)) {
      setState(() => _error = 'El importe debe ser estrictamente mayor a \$0.00.');
      return;
    }
    if (title.isEmpty) {
      setState(() => _error = 'Captura el concepto del movimiento.');
      return;
    }

    Navigator.of(context).pop(
      NewCashMovementResult(
        direction: _direction,
        amountCents: amountCents,
        paymentMethod: _paymentMethod,
        category: _category,
        title: title,
        description: _descController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isInflow = _direction == CashMovementDirection.inflow;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 44,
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
                  Expanded(
                    child: Text(
                      isInflow ? 'Registrar Ingreso' : 'Registrar Gasto Operativo',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandDarkSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Selector Ingreso / Egreso
              Row(
                children: [
                  Expanded(
                    child: _buildDirectionTab(
                      label: 'Ingreso (+)',
                      selected: isInflow,
                      activeColor: const Color(0xFF047857),
                      onTap: () => setState(() {
                        _direction = CashMovementDirection.inflow;
                        _category = _inflowCategories.first;
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildDirectionTab(
                      label: 'Gasto / Egreso (-)',
                      selected: !isInflow,
                      activeColor: AppColors.brandYellowDeep,
                      onTap: () => setState(() {
                        _direction = CashMovementDirection.outflow;
                        _category = _outflowCategories.first;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              const Text(
                'IMPORTE EXACTO (MXN • 2 DECIMALES) *',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandMuted,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.brandDarkSurface,
                ),
                decoration: _warmDecoration(
                  hint: '0.00',
                  prefixText: '\$ ',
                ),
              ),
              const SizedBox(height: 12),

              const Text(
                'CONCEPTO / TÍTULO *',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandMuted,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _titleController,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandDarkSurface,
                ),
                decoration: _warmDecoration(
                  hint: isInflow
                      ? 'Ej. Refuerzo de efectivo para compras'
                      : 'Ej. Combustible camioneta flete',
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CATEGORÍA',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _category,
                          isExpanded: true,
                          decoration: _warmDecoration(hint: 'Categoría'),
                          items: _availableCategories
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(
                                    c,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _category = v);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MÉTODO',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<CashPaymentMethod>(
                          initialValue: _paymentMethod,
                          isExpanded: true,
                          decoration: _warmDecoration(hint: 'Método'),
                          items: CashPaymentMethod.values
                              .map(
                                (m) => DropdownMenuItem(
                                  value: m,
                                  child: Text(
                                    m == CashPaymentMethod.cash
                                        ? 'Efectivo'
                                        : 'SPEI',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _paymentMethod = v);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              const Text(
                'DESCRIPCIÓN / REFERENCIA (OPCIONAL)',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandMuted,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _descController,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.brandDarkSurface,
                ),
                decoration: _warmDecoration(
                  hint: 'Ej. Vale #042, autorización o nota...',
                ),
              ),

              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.error,
                  ),
                ),
              ],
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandDarkSurface,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _submit,
                  child: Text(
                    isInflow ? 'Guardar Ingreso en Caja' : 'Guardar Gasto en Caja',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandYellow,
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

  Widget _buildDirectionTab({
    required String label,
    required bool selected,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? activeColor.withValues(alpha: 0.12) : AppColors.scaffoldBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? activeColor : AppColors.borderWarm,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: selected ? activeColor : AppColors.brandMuted,
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _warmDecoration({required String hint, String? prefixText}) {
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: const Color(0xFFFFFBF3),
      hintText: hint,
      prefixText: prefixText,
      hintStyle: const TextStyle(fontSize: 12, color: AppColors.brandMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFFDE68A)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFFDE68A)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.brandYellow, width: 1.5),
      ),
    );
  }
}

/// Modal de Corte Manual Diario y Arqueo (`cash_cuts` MVP v1.0).
class CashCutArqueoModal extends StatefulWidget {
  final String nextFolio;
  final int openingBalanceCents;
  final int totalInflowsCents;
  final int totalOutflowsCents;
  final int expectedBalanceCents;
  final List<CashCutRecord> recentCuts;

  const CashCutArqueoModal({
    super.key,
    required this.nextFolio,
    required this.openingBalanceCents,
    required this.totalInflowsCents,
    required this.totalOutflowsCents,
    required this.expectedBalanceCents,
    required this.recentCuts,
  });

  @override
  State<CashCutArqueoModal> createState() => _CashCutArqueoModalState();
}

class _CashCutArqueoModalState extends State<CashCutArqueoModal> {
  late final TextEditingController _countedController;
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _countedController = TextEditingController(
      text: (widget.expectedBalanceCents / 100.0).toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _countedController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  int get _countedCents {
    final val = double.tryParse(
          _countedController.text.trim().replaceAll(',', '.'),
        ) ??
        0.0;
    return (val * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final diffCents = CashRegisterDomain.computeCutDifferenceCents(
      countedCashCents: _countedCents,
      expectedBalanceCents: widget.expectedBalanceCents,
    );
    final isExact = diffCents == 0;
    final isShort = diffCents < 0;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 44,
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandDarkSurface,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            widget.nextFolio,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandYellow,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Corte de Caja y Arqueo Diario',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandDarkSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderWarm),
                ),
                child: Column(
                  children: [
                    _buildSummaryLine(
                      'Fondo Inicial',
                      NumberFormatter.formatCurrency(
                        widget.openingBalanceCents / 100.0,
                      ),
                    ),
                    _buildSummaryLine(
                      'Ingresos (+)',
                      '+${NumberFormatter.formatCurrency(widget.totalInflowsCents / 100.0)}',
                      valueColor: const Color(0xFF047857),
                    ),
                    _buildSummaryLine(
                      'Compras y Egresos (-)',
                      '-${NumberFormatter.formatCurrency(widget.totalOutflowsCents / 100.0)}',
                      valueColor: AppColors.error,
                    ),
                    const Divider(height: 14, color: AppColors.borderWarm),
                    _buildSummaryLine(
                      'Saldo Esperado en Caja',
                      NumberFormatter.formatCurrency(
                        widget.expectedBalanceCents / 100.0,
                      ),
                      bold: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              const Text(
                'EFECTIVO CONTADO FÍSICAMENTE (MXN)',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandMuted,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _countedController,
                onChanged: (_) => setState(() {}),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.brandDarkSurface,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFFFFBF3),
                  prefixText: '\$ ',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFFDE68A)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFFDE68A)),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isExact
                      ? const Color(0xFFECFDF5)
                      : isShort
                          ? const Color(0xFFFEF2F2)
                          : const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isExact
                        ? const Color(0xFFA7F3D0)
                        : isShort
                            ? const Color(0xFFFECACA)
                            : const Color(0xFFFDE68A),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isExact
                          ? 'Caja cuadrada al centavo'
                          : isShort
                              ? 'Faltante detectado'
                              : 'Sobrante detectado',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: isExact
                            ? const Color(0xFF065F46)
                            : isShort
                                ? const Color(0xFF991B1B)
                                : const Color(0xFF92400E),
                      ),
                    ),
                    Text(
                      '${diffCents > 0 ? '+' : ''}${NumberFormatter.formatCurrency(diffCents / 100.0)}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: isExact
                            ? const Color(0xFF047857)
                            : isShort
                                ? AppColors.error
                                : const Color(0xFFD97706),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _notesController,
                style: const TextStyle(fontSize: 12.5),
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: AppColors.scaffoldBackground,
                  hintText: 'Notas del cierre manual (opcional)...',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.borderWarm),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandYellow,
                    foregroundColor: AppColors.brandDarkSurface,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    final now = DateTime.now();
                    Navigator.of(context).pop(
                      CashCutRecord(
                        id: 'cut-${now.microsecondsSinceEpoch}',
                        folio: widget.nextFolio,
                        cutDate: now,
                        openingBalanceCents: widget.openingBalanceCents,
                        totalInflowsCents: widget.totalInflowsCents,
                        totalOutflowsCents: widget.totalOutflowsCents,
                        expectedBalanceCents: widget.expectedBalanceCents,
                        countedCashCents: _countedCents,
                        differenceCents: diffCents,
                        notes: _notesController.text.trim(),
                        createdAt: now,
                      ),
                    );
                  },
                  icon: const Icon(Icons.point_of_sale_rounded, size: 19),
                  label: const Text(
                    'Registrar Corte de Caja',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
              ),

              if (widget.recentCuts.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'CORTES RECIENTES REGISTRADOS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandMuted,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 6),
                ...widget.recentCuts.take(3).map(
                      (cut) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${cut.folio} • ${DateFormatter.formatDate(cut.cutDate)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.brandDarkSurface,
                                ),
                              ),
                            ),
                            Text(
                              'Diff: ${NumberFormatter.formatCurrency(cut.differenceCents / 100.0)}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: cut.differenceCents == 0
                                    ? const Color(0xFF047857)
                                    : AppColors.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryLine(
    String label,
    String value, {
    Color? valueColor,
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: bold ? AppColors.brandDarkSurface : AppColors.brandMuted,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 14 : 12.5,
              fontWeight: FontWeight.w800,
              color: valueColor ?? AppColors.brandDarkSurface,
            ),
          ),
        ],
      ),
    );
  }
}
