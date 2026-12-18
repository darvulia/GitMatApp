import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/utils/uuid_generator.dart';
import '../../domain/entities/delivery_cutoff.dart';
import 'new_delivery_cutoff_modal.dart';

/// Resultado devuelto por [DeliveryPackageFormModal].
class DeliveryPackageModalResult {
  final DeliveryPackageRecord? package;
  final bool addAnother;
  final bool deleteRequested;

  const DeliveryPackageModalResult({
    this.package,
    this.addAnother = false,
    this.deleteRequested = false,
  });
}

/// Ventana modal para agregar o editar un paquete limpio (`delivery_packages` MVP v1.0).
/// Precisión entera (`net_weight_grams`, centavos exactos sin redondeo comercial), 0% merma, sin QR ni báscula externa.
class DeliveryPackageFormModal extends StatefulWidget {
  final List<DeliveryMaterialOption> materials;
  final int packageSequenceNumber;
  final DeliveryPackageRecord? initialPackage;

  const DeliveryPackageFormModal({
    super.key,
    required this.materials,
    required this.packageSequenceNumber,
    this.initialPackage,
  });

  @override
  State<DeliveryPackageFormModal> createState() =>
      _DeliveryPackageFormModalState();
}

class _DeliveryPackageFormModalState extends State<DeliveryPackageFormModal> {
  static const List<_GradeOption> _gradeOptions = [
    _GradeOption(
      title: 'Grado A',
      subtitle: '99.9% Puro',
      badgeLabel: 'Grado A (99.9%)',
    ),
    _GradeOption(
      title: 'Grado B',
      subtitle: 'Estándar',
      badgeLabel: 'Grado B (Estándar)',
    ),
    _GradeOption(
      title: 'Especial',
      subtitle: 'Fundición',
      badgeLabel: 'Fundición Especial',
    ),
  ];

  late DeliveryMaterialOption _selectedMaterial;
  late _GradeOption _selectedGrade;
  DeliveryPackageType _selectedPackageType = DeliveryPackageType.sack;
  int _unitCount = 1;
  bool _useTonsUnit = false;

  final _weightController = TextEditingController();
  final _priceController = TextEditingController();
  final _notesController = TextEditingController();

  String? _validationError;

  bool get _isEditing => widget.initialPackage != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialPackage;
    if (initial != null) {
      _selectedMaterial = widget.materials.firstWhere(
        (m) => m.id == initial.materialId,
        orElse: () => widget.materials.first,
      );
      _selectedGrade = _gradeOptions.firstWhere(
        (g) =>
            g.badgeLabel.toLowerCase() ==
                initial.classificationLabel.toLowerCase() ||
            initial.classificationLabel
                .toLowerCase()
                .contains(g.title.toLowerCase()),
        orElse: () => _gradeOptions.first,
      );
      _selectedPackageType = initial.packageType;
      _unitCount = initial.packageCount > 0 ? initial.packageCount : 1;
      _weightController.text = initial.netWeightKg.toStringAsFixed(2);
      _priceController.text =
          (initial.salePricePerKgCents / 100.0).toStringAsFixed(2);
      _notesController.text = initial.notes;
    } else {
      _selectedMaterial = widget.materials.first;
      _selectedGrade = _gradeOptions.first;
      _selectedPackageType = DeliveryPackageType.sack;
      _unitCount = 1;
      _weightController.text = '';
      _priceController.text =
          (_selectedMaterial.pricePerKgCents / 100.0).toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  int get _parsedNetWeightGrams {
    final raw = double.tryParse(
          _weightController.text.trim().replaceAll(',', '.'),
        ) ??
        0.0;
    if (raw <= 0) return 0;
    return _useTonsUnit ? (raw * 1000000).round() : (raw * 1000).round();
  }

  int get _parsedPricePerKgCents {
    final raw = double.tryParse(
          _priceController.text.trim().replaceAll(',', '.'),
        ) ??
        0.0;
    if (raw <= 0) return 0;
    return (raw * 100).round();
  }

  int get _calculatedSubtotalCents =>
      ((_parsedNetWeightGrams * _parsedPricePerKgCents) / 1000).round();

  void _toggleUnit(bool useTons) {
    if (_useTonsUnit == useTons) return;
    final currentGrams = _parsedNetWeightGrams;
    setState(() {
      _useTonsUnit = useTons;
      if (currentGrams > 0) {
        final converted =
            useTons ? (currentGrams / 1000000.0) : (currentGrams / 1000.0);
        _weightController.text =
            useTons ? converted.toStringAsFixed(3) : converted.toStringAsFixed(2);
      }
    });
  }

  void _submit({required bool addAnother}) {
    final netGrams = _parsedNetWeightGrams;
    final priceCents = _parsedPricePerKgCents;

    if (_unitCount <= 0) {
      setState(() => _validationError = 'La cantidad de empaques debe ser mayor a 0.');
      return;
    }
    if (netGrams <= 0) {
      setState(() => _validationError = 'Captura un peso neto limpio mayor a 0.');
      return;
    }
    if (priceCents <= 0) {
      setState(() => _validationError = 'El precio de venta por kg debe ser mayor a \$0.00.');
      return;
    }

    final existing = widget.initialPackage;
    final record = DeliveryPackageRecord(
      id: existing?.id ?? UuidGenerator.v4(),
      materialId: _selectedMaterial.id,
      materialName: _selectedMaterial.name,
      materialSymbol: _selectedMaterial.symbol,
      classificationLabel: _selectedGrade.badgeLabel,
      packageType: _selectedPackageType,
      packageCount: _unitCount,
      netWeightGrams: netGrams,
      shrinkagePctBasisPoints: 0, // Regla MVP: 0% merma en entregas limpias
      referencePricePerKgCents: priceCents,
      salePricePerKgCents: priceCents,
      notes: _notesController.text.trim(),
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    Navigator.of(context).pop(
      DeliveryPackageModalResult(
        package: record,
        addAnother: addAnother,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxHeight = MediaQuery.of(context).size.height * 0.93;
    final seq = widget.packageSequenceNumber.toString().padLeft(2, '0');
    final netKg = _parsedNetWeightGrams / 1000.0;
    final avgPerUnitKg = _unitCount > 0 ? (netKg / _unitCount) : 0.0;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.scaffoldBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.fromLTRB(18, 12, 18, 18 + bottomInset),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Drag Handle ────────────────────────────────────────────
                Center(
                  child: Container(
                    width: 46,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.borderWarm,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // ── Encabezado Modal Estilizado ────────────────────────────
                Container(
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
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.brandDarkSurface,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.inventory_2_rounded,
                                        size: 13,
                                        color: AppColors.brandYellow,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        '#PQ-$seq • ${_isEditing ? 'Editar Paquete' : 'Paquete Nuevo'}',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F8F2),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: const Color(0xFFC2EED9),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.verified_rounded,
                                        size: 13,
                                        color: Color(0xFF0A6C45),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        '0% Merma',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF0A6C45),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF1F5F9),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: AppColors.brandDarkSurface,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _isEditing
                            ? 'Editar Paquete del Corte'
                            : 'Agregar Paquete al Corte',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandDarkSurface,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Especificación de material clasificado limpio para despacho directo a fundidora.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.brandMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // ── TARJETA RESUMEN DEL LOTE (Hero Card Azul Marino) ───────
                _buildLotHeroCard(netKg),
                const SizedBox(height: 14),

                // ── 1. SELECCIÓN DE MATERIAL Y CALIDAD ─────────────────────
                _buildStepCard(
                  stepNumber: '1',
                  title: 'Selección de Material y Calidad',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TIPO DE METAL LIMPIO',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandMuted,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildMaterialGrid(),
                      const SizedBox(height: 12),
                      const Text(
                        'GRADO DE PUREZA Y CALIDAD',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandMuted,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: List.generate(_gradeOptions.length, (i) {
                          final g = _gradeOptions[i];
                          final selected = _selectedGrade.title == g.title;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: i < _gradeOptions.length - 1 ? 8 : 0,
                              ),
                              child: GestureDetector(
                                onTap: () => setState(() => _selectedGrade = g),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 9,
                                    horizontal: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.brandDarkSurface
                                        : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.brandDarkSurface
                                          : AppColors.borderWarm,
                                      width: selected ? 2 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        g.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: selected
                                              ? Colors.white
                                              : AppColors.brandDarkSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        g.subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w600,
                                          color: selected
                                              ? AppColors.brandYellow
                                              : AppColors.brandMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F8F2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFC2EED9)),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              size: 19,
                              color: Color(0xFF0A6C45),
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Material Limpio Certificado (0% Merma)',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0A6C45),
                                    ),
                                  ),
                                  Text(
                                    'Regla MVP: 100% peso neto cobrable sin deducción',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFF0A6C45),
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
                const SizedBox(height: 12),

                // ── 2. TIPO DE EMPAQUE Y PRESENTACIÓN (4 tipos MVP) ────────
                _buildStepCard(
                  stepNumber: '2',
                  title: 'Tipo de Empaque y Presentación',
                  child: Column(
                    children: [
                      _buildPackageTypeGrid(avgPerUnitKg),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.borderWarm),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Cantidad de ${_selectedPackageType.displayName}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                  ),
                                  const Text(
                                    'Conteo físico verificado',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: AppColors.brandMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              children: [
                                _buildCounterButton(
                                  label: '−',
                                  onTap: () {
                                    if (_unitCount > 1) {
                                      setState(() => _unitCount--);
                                    }
                                  },
                                ),
                                SizedBox(
                                  width: 38,
                                  child: Text(
                                    '$_unitCount',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                  ),
                                ),
                                _buildCounterButton(
                                  label: '+',
                                  onTap: () => setState(() => _unitCount++),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // ── 3. CANTIDAD Y PESAJE NETO ──────────────────────────────
                _buildStepCard(
                  stepNumber: '3',
                  title: 'Pesaje Neto del Paquete',
                  trailing: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildUnitPill('kg', !_useTonsUnit, () => _toggleUnit(false)),
                        _buildUnitPill('t', _useTonsUnit, () => _toggleUnit(true)),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Flexible(
                            child: Text(
                              'PESO NETO REGISTRADO',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandMuted,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFA7F3D0),
                              ),
                            ),
                            child: const Text(
                              'Sin merma (100% cobrable)',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF047857),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _weightController,
                        onChanged: (_) => setState(() {}),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: AppColors.brandDarkSurface,
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          hintText: _useTonsUnit ? '1.250' : '1250.00',
                          hintStyle: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF94A3B8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          suffixIcon: Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: Center(
                              widthFactor: 1,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE2E8F0),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _useTonsUnit ? 't' : 'kg',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.brandMuted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                              width: 1.5,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: AppColors.brandYellow,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'PRECIO DE VENTA / KG (MXN EXACTO 2D)',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandMuted,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _priceController,
                        onChanged: (_) => setState(() {}),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandDarkSurface,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          prefixText: '\$ ',
                          prefixStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandMuted,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.brandYellow,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // ── 4. OBSERVACIONES ───────────────────────────────────────
                _buildStepCard(
                  stepNumber: '4',
                  title: 'Notas del Paquete (Opcional)',
                  child: TextField(
                    controller: _notesController,
                    maxLines: 2,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.brandDarkSurface,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      hintText:
                          'Instrucciones de flejado, estiba o referencia del paquete...',
                      hintStyle: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.brandMuted,
                      ),
                      contentPadding: const EdgeInsets.all(10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.brandYellow,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),

                if (_validationError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _validationError!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.error,
                    ),
                  ),
                ],
                const SizedBox(height: 14),

                // ── BOTONES DE ACCIÓN PROMINENTES ──────────────────────────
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
                    onPressed: () => _submit(addAnother: false),
                    icon: Icon(
                      _isEditing
                          ? Icons.save_rounded
                          : Icons.add_circle_rounded,
                      size: 20,
                    ),
                    label: Text(
                      _isEditing
                          ? 'Guardar Cambios del Paquete'
                          : 'Agregar Paquete al Corte',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFF1F5F9),
                            foregroundColor: AppColors.brandDarkSurface,
                            side: const BorderSide(color: Color(0xFFE2E8F0)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded, size: 17),
                          label: const Text(
                            'Cancelar',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: _isEditing
                                ? const Color(0xFFFEF2F2)
                                : AppColors.surfacePure,
                            foregroundColor: _isEditing
                                ? const Color(0xFFB91C1C)
                                : AppColors.brandDarkSurface,
                            side: BorderSide(
                              color: _isEditing
                                  ? const Color(0xFFFECACA)
                                  : AppColors.borderWarm,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _isEditing
                              ? () => Navigator.of(context).pop(
                                    const DeliveryPackageModalResult(
                                      deleteRequested: true,
                                    ),
                                  )
                              : () => _submit(addAnother: true),
                          icon: Icon(
                            _isEditing
                                ? Icons.delete_outline_rounded
                                : Icons.playlist_add_rounded,
                            size: 17,
                            color: _isEditing
                                ? const Color(0xFFB91C1C)
                                : AppColors.brandYellowDeep,
                          ),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _isEditing ? 'Eliminar Lote' : 'Guardar y Otro',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLotHeroCard(double netKg) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.brandDarkSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF334155)),
        boxShadow: const [AppShadows.cardDark],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned(
              right: -24,
              bottom: -24,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.brandYellow.withValues(alpha: 0.12),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.brandYellow
                                    .withValues(alpha: 0.20),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.brandYellow
                                      .withValues(alpha: 0.40),
                                ),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.recycling_rounded,
                                  size: 19,
                                  color: AppColors.brandYellow,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'RESUMEN DEL LOTE',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brandYellow,
                                      letterSpacing: 0.7,
                                    ),
                                  ),
                                  Text(
                                    _selectedMaterial.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF064E3B).withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: const Color(0xFF10B981)
                                .withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          _selectedGrade.badgeLabel,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF34D399),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFF334155)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Peso Neto Limpio',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFCBD5E1),
                                ),
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '${NumberFormatter.formatNumber(netKg)} kg',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.brandYellow,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.inventory_2_rounded,
                                    size: 13,
                                    color: Color(0xFF34D399),
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      '$_unitCount ${_unitCount == 1 ? _selectedPackageType.displayName : _selectedPackageType.pluralLabel}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF34D399),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFF334155)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Subtotal Exacto',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFCBD5E1),
                                ),
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  NumberFormatter.formatCurrency(
                                    _calculatedSubtotalCents / 100.0,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${NumberFormatter.formatCurrency(_parsedPricePerKgCents / 100.0)} / kg venta',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Color(0xFFCBD5E1),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFF334155).withValues(alpha: 0.7),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.category_outlined,
                                size: 15,
                                color: AppColors.brandYellow,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Empaque: ${_selectedPackageType.displayName}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFFCBD5E1),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              size: 14,
                              color: Color(0xFF34D399),
                            ),
                            SizedBox(width: 4),
                            Text(
                              '0% Merma',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF34D399),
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
          ],
        ),
      ),
    );
  }

  Widget _buildStepCard({
    required String stepNumber,
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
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
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.brandYellow.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    stepNumber,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: AppColors.brandYellowDeep,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandDarkSurface,
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing,
              ],
            ],
          ),
          const SizedBox(height: 10),
          Divider(
            height: 1,
            color: AppColors.borderWarm.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildMaterialGrid() {
    final rows = <Widget>[];
    for (int i = 0; i < widget.materials.length; i += 2) {
      final first = widget.materials[i];
      final second =
          (i + 1 < widget.materials.length) ? widget.materials[i + 1] : null;
      rows.add(
        Padding(
          padding: EdgeInsets.only(
            bottom: (i + 2 < widget.materials.length) ? 8 : 0,
          ),
          child: Row(
            children: [
              Expanded(child: _buildMaterialOptionCard(first)),
              const SizedBox(width: 8),
              Expanded(
                child: second != null
                    ? _buildMaterialOptionCard(second)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _buildMaterialOptionCard(DeliveryMaterialOption mat) {
    final selected = _selectedMaterial.id == mat.id;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMaterial = mat;
          _priceController.text = (mat.pricePerKgCents / 100.0).toStringAsFixed(2);
        });
      },
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.brandYellow.withValues(alpha: 0.12)
              : AppColors.surfacePure,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.brandYellow : AppColors.borderWarm,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.brandYellow
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  mat.symbol,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: AppColors.brandDarkSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mat.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandDarkSurface,
                    ),
                  ),
                  Text(
                    '${NumberFormatter.formatCurrency(mat.pricePerKgCents / 100.0)}/kg',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? AppColors.brandYellowDeep
                          : AppColors.brandMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle_rounded,
                size: 16,
                color: AppColors.brandYellowDeep,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPackageTypeGrid(double avgPerUnitKg) {
    final types = DeliveryPackageType.values;
    final rows = <Widget>[];
    for (int i = 0; i < types.length; i += 2) {
      final first = types[i];
      final second = (i + 1 < types.length) ? types[i + 1] : null;
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: (i + 2 < types.length) ? 8 : 0),
          child: Row(
            children: [
              Expanded(child: _buildPackageTypeCard(first, avgPerUnitKg)),
              const SizedBox(width: 8),
              Expanded(
                child: second != null
                    ? _buildPackageTypeCard(second, avgPerUnitKg)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _buildPackageTypeCard(DeliveryPackageType type, double avgPerUnitKg) {
    final selected = _selectedPackageType == type;
    final icon = switch (type) {
      DeliveryPackageType.sack => Icons.shopping_bag_outlined,
      DeliveryPackageType.bale => Icons.view_column_rounded,
      DeliveryPackageType.drum => Icons.propane_tank_outlined,
      DeliveryPackageType.cube => Icons.widgets_outlined,
    };
    final subtitle = selected && avgPerUnitKg > 0
        ? '~${avgPerUnitKg.toStringAsFixed(0)} kg c/u'
        : switch (type) {
            DeliveryPackageType.sack => 'Costal / Saco',
            DeliveryPackageType.bale => 'Comprimido',
            DeliveryPackageType.drum => 'Sellado',
            DeliveryPackageType.cube => 'Compactado',
          };

    return GestureDetector(
      onTap: () => setState(() => _selectedPackageType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.brandYellow.withValues(alpha: 0.12)
              : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.brandYellow : AppColors.borderWarm,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 21,
              color: selected
                  ? AppColors.brandYellowDeep
                  : AppColors.brandMuted,
            ),
            const SizedBox(height: 4),
            Text(
              type.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: AppColors.brandDarkSurface,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? AppColors.brandYellowDeep
                    : AppColors.brandMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCounterButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.surfacePure,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderWarm),
          boxShadow: const [AppShadows.soft],
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.brandDarkSurface,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUnitPill(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: active ? AppColors.brandDarkSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : AppColors.brandMuted,
          ),
        ),
      ),
    );
  }
}

class _GradeOption {
  final String title;
  final String subtitle;
  final String badgeLabel;

  const _GradeOption({
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
  });
}
