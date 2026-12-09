import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/material_types.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/floating_nav_bar.dart';
import '../../domain/entities/purchase_item.dart';
import '../providers/purchases_provider.dart';

enum _PurchasePaymentMethod {
  cash('CASH', 'Efectivo • Caja Única'),
  spei('SPEI_TRANSFER', 'Transferencia SPEI');

  final String code;
  final String label;

  const _PurchasePaymentMethod(this.code, this.label);
}

/// Pantalla de registro de Nueva Compra de Material (MVP v1.0).
/// Diseño Kinetic Amber, precisión entera (gramos/centavos, `rounding = none`) y pago inmediato (`PAID`).
class NewPurchaseScreen extends ConsumerStatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const NewPurchaseScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  ConsumerState<NewPurchaseScreen> createState() => _NewPurchaseScreenState();
}

class _NewPurchaseScreenState extends ConsumerState<NewPurchaseScreen> {
  MetalType _selectedMaterial = MetalType.acero;
  MaterialQuality _selectedQuality = MaterialQuality.primera;
  _PurchasePaymentMethod _paymentMethod = _PurchasePaymentMethod.cash;

  final _grossController = TextEditingController();
  final _wasteController = TextEditingController(text: '0');
  final _priceController = TextEditingController();
  final _supplierController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  String? _validationError;

  // Cálculos en enteros (gramos y centavos exactos, `rounding = none`)
  int get _grossGrams {
    final parsed =
        double.tryParse(_grossController.text.trim().replaceAll(',', '.')) ??
            0.0;
    return parsed > 0 ? (parsed * 1000).round() : 0;
  }

  int get _wasteGrams {
    final parsed =
        double.tryParse(_wasteController.text.trim().replaceAll(',', '.')) ??
            0.0;
    return parsed > 0 ? (parsed * 1000).round() : 0;
  }

  int get _netGrams => (_grossGrams - _wasteGrams).clamp(0, _grossGrams);

  int get _pricePerKgCents {
    final parsed =
        double.tryParse(_priceController.text.trim().replaceAll(',', '.')) ??
            0.0;
    return parsed > 0 ? (parsed * 100).round() : 0;
  }

  int get _totalPayableCents =>
      ((_netGrams * _pricePerKgCents) / 1000).round();

  double get _wastePct =>
      _grossGrams > 0 ? (_wasteGrams / _grossGrams) * 100.0 : 0.0;

  @override
  void initState() {
    super.initState();
    _applyDefaultPrice();
  }

  void _applyDefaultPrice() {
    final int defaultCents = switch (_selectedMaterial) {
      MetalType.acero => 600,
      MetalType.bronce => 9000,
      MetalType.cobre => 15000,
      MetalType.aluminio => 3000,
    };
    _priceController.text = (defaultCents / 100.0).toStringAsFixed(2);
  }

  @override
  void dispose() {
    _grossController.dispose();
    _wasteController.dispose();
    _priceController.dispose();
    _supplierController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _savePurchase() async {
    if (_grossGrams <= 0) {
      setState(() => _validationError = 'El peso bruto debe ser mayor a 0 kg.');
      return;
    }
    if (_wasteGrams > _grossGrams) {
      setState(
        () => _validationError =
            'La merma no puede superar el peso bruto capturado.',
      );
      return;
    }
    if (_netGrams <= 0) {
      setState(
        () => _validationError = 'El peso neto aprovechable debe ser mayor a 0 kg.',
      );
      return;
    }
    if (_pricePerKgCents <= 0) {
      setState(
        () => _validationError = 'El precio por kg debe ser mayor a \$0.00.',
      );
      return;
    }

    setState(() {
      _validationError = null;
      _isLoading = true;
    });

    try {
      final rawNotes = _notesController.text.trim();
      final paymentTag = 'Pago: ${_paymentMethod.label}';
      final combinedNotes =
          rawNotes.isEmpty ? paymentTag : '$rawNotes • $paymentTag';

      final purchase = PurchaseItem.create(
        materialType: _selectedMaterial,
        quality: _selectedQuality,
        unit: UnitType.kilogramos,
        grossQuantity: _grossGrams / 1000.0,
        wasteQuantity: _wasteGrams / 1000.0,
        unitPrice: _pricePerKgCents / 100.0,
        supplierName: _supplierController.text.trim().isEmpty
            ? null
            : _supplierController.text.trim(),
        notes: combinedNotes,
        purchaseDate: _selectedDate,
      );

      final repo = ref.read(purchasesRepositoryProvider);
      await repo.insertPurchase(purchase);
      ref.invalidate(purchasesListStreamProvider);
      ref.invalidate(purchasesSummaryProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Compra de ${_selectedMaterial.displayName} (${NumberFormatter.formatCurrency(_totalPayableCents / 100.0)}) pagada y registrada',
            ),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _validationError = 'Error al guardar compra: $e');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.scaffoldBackground, // #FBF9F5
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── TopAppBar Homologada del HTML ──────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBackground,
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.borderWarm.withValues(alpha: 0.85),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surfacePure,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.borderWarm),
                        boxShadow: const [AppShadows.soft],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: 20,
                          color: AppColors.brandDarkSurface,
                        ),
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Registrar Compra de Material',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandDarkSurface,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Pago inmediato (PAID) • Importe exacto a 2 decimales sin redondeo',
                          ),
                          backgroundColor: AppColors.brandDarkSurface,
                        ),
                      );
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surfacePure,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.borderWarm),
                        boxShadow: const [AppShadows.soft],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Icon(
                            Icons.notifications_none_rounded,
                            size: 20,
                            color: AppColors.brandDarkSurface,
                          ),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: AppColors.brandYellow,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.5,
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
            ),

            // ── Contenido del Formulario Desplazable ───────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 130),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. TIPO DE MATERIAL (Grid 4 columnas)
                    const Text(
                      'TIPO DE MATERIAL',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandMuted,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: MetalType.values.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final mat = entry.value;
                        final selected = mat == _selectedMaterial;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right:
                                  idx < MetalType.values.length - 1 ? 8 : 0,
                            ),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedMaterial = mat;
                                  _applyDefaultPrice();
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfacePure,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.brandDarkSurface
                                        : AppColors.borderWarm,
                                    width: selected ? 2 : 1,
                                  ),
                                  boxShadow: const [AppShadows.soft],
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? AppColors.brandDarkSurface
                                            : AppColors.brandYellowLight,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Center(
                                        child: Icon(
                                          selected
                                              ? Icons.category_rounded
                                              : Icons.category_outlined,
                                          size: 20,
                                          color: selected
                                              ? AppColors.brandYellow
                                              : AppColors.brandYellowDeep,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        mat.displayName,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: selected
                                              ? AppColors.brandDarkSurface
                                              : AppColors.brandMuted,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // 2. CALIDAD DEL MATERIAL
                    const Text(
                      'CALIDAD DEL MATERIAL',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandMuted,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: MaterialQuality.values.map((q) {
                        final selected = q == _selectedQuality;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedQuality = q),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.brandYellow
                                  : AppColors.surfacePure,
                              borderRadius: BorderRadius.circular(999),
                              border: selected
                                  ? null
                                  : Border.all(color: AppColors.borderWarm),
                              boxShadow: const [AppShadows.soft],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (selected) ...[
                                  const Icon(
                                    Icons.check_rounded,
                                    size: 17,
                                    color: AppColors.brandDarkSurface,
                                  ),
                                  const SizedBox(width: 5),
                                ],
                                Text(
                                  q.displayName,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: selected
                                        ? AppColors.brandDarkSurface
                                        : AppColors.brandMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // 3. CAMPOS NUMÉRICOS Y DE FECHA (Grid 2 columnas)
                    Row(
                      children: [
                        Expanded(
                          child: _buildIconInputCard(
                            icon: Icons.scale_rounded,
                            label: 'Peso Bruto (kg)',
                            controller: _grossController,
                            hint: '0',
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d{0,3}'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildIconInputCard(
                            icon: Icons.cleaning_services_rounded,
                            label: 'Merma suciedad (kg)',
                            controller: _wasteController,
                            hint: '0',
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d{0,3}'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildIconInputCard(
                            icon: Icons.attach_money_rounded,
                            label: 'Precio por kg (\$)',
                            controller: _priceController,
                            hint: '0.00',
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d{0,2}'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: _pickDate,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 11,
                              ),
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
                                        Icons.calendar_today_rounded,
                                        size: 17,
                                        color: AppColors.brandDarkSurface,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Fecha de compra',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.brandMuted,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            DateFormatter.formatDate(
                                              _selectedDate,
                                            ),
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.brandDarkSurface,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Método de Pago Inmediato (Regla MVP `immediate`: CASH / SPEI_TRANSFER)
                    Row(
                      children: _PurchasePaymentMethod.values
                          .asMap()
                          .entries
                          .map((entry) {
                        final idx = entry.key;
                        final method = entry.value;
                        final selected = _paymentMethod == method;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: idx == 0 ? 10 : 0),
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _paymentMethod = method),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.brandDarkSurface
                                      : AppColors.surfacePure,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.brandDarkSurface
                                        : AppColors.borderWarm,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      method == _PurchasePaymentMethod.cash
                                          ? Icons.payments_outlined
                                          : Icons.account_balance_rounded,
                                      size: 15,
                                      color: selected
                                          ? AppColors.brandYellow
                                          : AppColors.brandMuted,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        method == _PurchasePaymentMethod.cash
                                            ? 'Efectivo (Inmediato)'
                                            : 'SPEI (Inmediato)',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: selected
                                              ? Colors.white
                                              : AppColors.brandDarkSurface,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // 4. TARJETA DE RESUMEN DE CÁLCULO
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfacePure,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.borderWarm),
                        boxShadow: const [AppShadows.soft],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Flexible(
                                child: Text(
                                  'Peso Neto Aprovechable:',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.brandMuted,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${NumberFormatter.formatNumber(_netGrams / 1000.0)} kg',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF15803D),
                                ),
                              ),
                            ],
                          ),
                          if (_wasteGrams > 0) ...[
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Descuento por Merma:',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.brandMuted,
                                  ),
                                ),
                                Text(
                                  '-${NumberFormatter.formatNumber(_wasteGrams / 1000.0)} kg (${_wastePct.toStringAsFixed(1)}%)',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brandYellowDeep,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 12),
                          const Divider(height: 1, color: AppColors.borderWarm),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'TOTAL A PAGAR:',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandDarkSurface,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    NumberFormatter.formatCurrency(
                                      _totalPayableCents / 100.0,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.brandYellow,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 5. CAMPOS OPCIONALES
                    _buildOptionalTextCard(
                      icon: Icons.person_outline_rounded,
                      controller: _supplierController,
                      hint: 'Proveedor / Vendedor (Opcional)',
                    ),
                    const SizedBox(height: 10),
                    _buildOptionalTextCard(
                      icon: Icons.notes_rounded,
                      controller: _notesController,
                      hint: 'Notas / Observaciones sobre suciedad (Opcional)',
                    ),

                    if (_validationError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _validationError!,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),

                    // 6. BOTÓN DE ACCIÓN PRINCIPAL
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandYellow,
                          foregroundColor: AppColors.brandDarkSurface,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        onPressed: _isLoading ? null : _savePurchase,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.brandDarkSurface,
                                ),
                              )
                            : const Icon(Icons.check_circle_outline, size: 20),
                        label: Text(
                          _isLoading
                              ? 'GUARDANDO COMPRA...'
                              : 'GUARDAR REGISTRO DE COMPRA',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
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
      ),

      // ── Cápsula Inferior Flotante Obligatoria ──────────────────────────────
      bottomNavigationBar: FloatingAmberBottomNav(
        currentIndex: 0,
        onTabSelected: (index) {
          Navigator.of(context).pop();
          widget.onNavigateTab?.call(index);
        },
        onAddPressed: () {},
      ),
    );
  }

  Widget _buildIconInputCard({
    required IconData icon,
    required String label,
    required TextEditingController controller,
    required String hint,
    required TextInputType keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
              color: AppColors.brandYellowLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Icon(icon, size: 18, color: AppColors.brandYellowDeep),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandMuted,
                  ),
                ),
                TextField(
                  controller: controller,
                  onChanged: (_) => setState(() {}),
                  keyboardType: keyboardType,
                  inputFormatters: inputFormatters,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandDarkSurface,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.only(top: 2),
                    hintText: hint,
                    hintStyle: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandMuted.withValues(alpha: 0.45),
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

  Widget _buildOptionalTextCard({
    required IconData icon,
    required TextEditingController controller,
    required String hint,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderWarm),
        boxShadow: const [AppShadows.soft],
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.brandDarkSurface),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.brandDarkSurface,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: hint,
                hintStyle: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.brandMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
