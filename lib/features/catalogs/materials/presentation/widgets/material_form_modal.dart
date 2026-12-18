import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../app/theme/app_colors.dart';

/// Resultado devuelto por [MaterialFormModal] al guardar un material.
class MaterialFormResult {
  final bool isNewRecord;
  final String code;
  final String name;
  final String description;
  final String materialType; // cobre, bronce, aluminio, acero
  final String classificationLabel; // No Ferrosos, Ferrosos, Aleaciones
  final String qualityGrade;
  final double pricePerKg;
  final double salePricePerKg;
  final double defaultShrinkagePct;
  final bool isActive;

  const MaterialFormResult({
    required this.isNewRecord,
    required this.code,
    required this.name,
    required this.description,
    required this.materialType,
    required this.classificationLabel,
    required this.qualityGrade,
    required this.pricePerKg,
    this.salePricePerKg = 0.0,
    required this.defaultShrinkagePct,
    required this.isActive,
  });
}

/// Ventana modal Kinetic Amber para registrar o editar un material del catálogo.
/// Respeta estrictamente el alcance MVP v1.0:
/// - 100% offline (cero imágenes o fuentes remotas)
/// - Redondeo `none` (precio exacto a 2 decimales MXN/kg)
/// - Sin roles/supervisores ni cotización LME externa
/// - Borrado lógico mediante estado `is_active`
class MaterialFormModal extends StatefulWidget {
  final bool isEdit;
  final String initialCode;
  final String? suggestedNewCode;
  final String initialName;
  final String initialDescription;
  final String initialMaterialType;
  final String initialClassificationLabel;
  final double initialPricePerKg;
  final double initialSalePricePerKg;
  final double initialShrinkagePct;
  final bool initialIsActive;
  final Future<void> Function(MaterialFormResult result) onSave;

  const MaterialFormModal({
    super.key,
    required this.isEdit,
    required this.initialCode,
    this.suggestedNewCode,
    required this.initialName,
    required this.initialDescription,
    required this.initialMaterialType,
    required this.initialClassificationLabel,
    required this.initialPricePerKg,
    this.initialSalePricePerKg = 0.0,
    required this.initialShrinkagePct,
    required this.initialIsActive,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    required bool isEdit,
    required String initialCode,
    String? suggestedNewCode,
    required String initialName,
    required String initialDescription,
    required String initialMaterialType,
    required String initialClassificationLabel,
    required double initialPricePerKg,
    double initialSalePricePerKg = 0.0,
    required double initialShrinkagePct,
    required bool initialIsActive,
    required Future<void> Function(MaterialFormResult result) onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.brandDarkSurface.withValues(alpha: 0.52),
      builder: (_) => MaterialFormModal(
        isEdit: isEdit,
        initialCode: initialCode,
        suggestedNewCode: suggestedNewCode,
        initialName: initialName,
        initialDescription: initialDescription,
        initialMaterialType: initialMaterialType,
        initialClassificationLabel: initialClassificationLabel,
        initialPricePerKg: initialPricePerKg,
        initialSalePricePerKg: initialSalePricePerKg,
        initialShrinkagePct: initialShrinkagePct,
        initialIsActive: initialIsActive,
        onSave: onSave,
      ),
    );
  }

  @override
  State<MaterialFormModal> createState() => _MaterialFormModalState();
}

class _MaterialFormModalState extends State<MaterialFormModal> {
  static const List<String> _qualityGrades = [
    '1ra Calidad (Limpio)',
    '2da Calidad (Sulfatado)',
    'Mixta Revolvedura',
  ];

  late bool _isEditMode;
  late TextEditingController _codeCtrl;
  late TextEditingController _nameCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _salePriceCtrl;
  late TextEditingController _descCtrl;

  late String _selectedCategory; // No Ferrosos, Ferrosos, Aleaciones
  late String _selectedMetalType; // cobre, bronce, aluminio, acero
  late String _selectedQuality;
  late double _shrinkagePct;
  late bool _isActive;

  bool _isSaving = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.isEdit;
    _codeCtrl = TextEditingController(text: widget.initialCode);
    _nameCtrl = TextEditingController(text: widget.initialName);
    _priceCtrl = TextEditingController(
      text: widget.initialPricePerKg > 0
          ? widget.initialPricePerKg.toStringAsFixed(2)
          : '',
    );
    _salePriceCtrl = TextEditingController(
      text: widget.initialSalePricePerKg > 0
          ? widget.initialSalePricePerKg.toStringAsFixed(2)
          : '',
    );
    _descCtrl = TextEditingController(text: widget.initialDescription);

    _selectedCategory = _normalizeCategory(widget.initialClassificationLabel);
    _selectedMetalType = widget.initialMaterialType.toLowerCase();
    _selectedQuality = _inferQuality(widget.initialDescription);
    _shrinkagePct = widget.initialShrinkagePct.clamp(0.0, 10.0);
    _isActive = widget.initialIsActive;

    _codeCtrl.addListener(_refreshPreview);
    _nameCtrl.addListener(_refreshPreview);
    _descCtrl.addListener(_refreshPreview);
  }

  void _refreshPreview() {
    if (mounted) setState(() {});
  }

  String _normalizeCategory(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('ferroso') && !lower.contains('no')) {
      return 'Ferrosos';
    }
    if (lower.contains('aleaci')) {
      return 'Aleaciones';
    }
    return 'No Ferrosos';
  }

  String _inferQuality(String desc) {
    final lower = desc.toLowerCase();
    if (lower.contains('2da') || lower.contains('sulfat')) {
      return _qualityGrades[1];
    }
    if (lower.contains('mixt') || lower.contains('revolvedura')) {
      return _qualityGrades[2];
    }
    return _qualityGrades[0];
  }

  @override
  void dispose() {
    _codeCtrl.removeListener(_refreshPreview);
    _nameCtrl.removeListener(_refreshPreview);
    _descCtrl.removeListener(_refreshPreview);
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _salePriceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _switchMode(bool toEdit) {
    if (_isEditMode == toEdit) return;
    if (toEdit && !widget.isEdit) return; // No hay registro previo que editar

    setState(() {
      _isEditMode = toEdit;
      _validationError = null;
      if (!toEdit) {
        _codeCtrl.text = widget.suggestedNewCode ??
            'MAT-${(DateTime.now().millisecondsSinceEpoch % 90000) + 10000}';
        _nameCtrl.clear();
        _priceCtrl.clear();
        _salePriceCtrl.clear();
        _descCtrl.clear();
        _selectedCategory = 'No Ferrosos';
        _selectedMetalType = 'cobre';
        _selectedQuality = _qualityGrades[0];
        _shrinkagePct = 1.5;
        _isActive = true;
      } else {
        _codeCtrl.text = widget.initialCode;
        _nameCtrl.text = widget.initialName;
        _priceCtrl.text = widget.initialPricePerKg > 0
            ? widget.initialPricePerKg.toStringAsFixed(2)
            : '';
        _salePriceCtrl.text = widget.initialSalePricePerKg > 0
            ? widget.initialSalePricePerKg.toStringAsFixed(2)
            : '';
        _descCtrl.text = widget.initialDescription;
        _selectedCategory = _normalizeCategory(widget.initialClassificationLabel);
        _selectedMetalType = widget.initialMaterialType.toLowerCase();
        _selectedQuality = _inferQuality(widget.initialDescription);
        _shrinkagePct = widget.initialShrinkagePct.clamp(0.0, 10.0);
        _isActive = widget.initialIsActive;
      }
    });
  }

  Future<void> _handleSubmit() async {
    if (_isSaving) return;

    final name = _nameCtrl.text.trim();
    final code = _codeCtrl.text.trim().toUpperCase();
    final priceRaw = _priceCtrl.text.trim().replaceAll(',', '');
    final parsedPrice = double.tryParse(priceRaw);
    final salePriceRaw = _salePriceCtrl.text.trim().replaceAll(',', '');
    final parsedSalePrice =
        salePriceRaw.isEmpty ? 0.0 : double.tryParse(salePriceRaw);

    if (name.isEmpty) {
      setState(() => _validationError = 'Ingresa el nombre comercial del material.');
      return;
    }
    if (parsedPrice == null || parsedPrice <= 0) {
      setState(() => _validationError = 'Ingresa un precio de compra mayor a \$0.00.');
      return;
    }
    if (parsedSalePrice == null || parsedSalePrice < 0) {
      setState(() => _validationError = 'El precio de venta no puede ser negativo.');
      return;
    }
    if (_shrinkagePct < 0 || _shrinkagePct > 100) {
      setState(() => _validationError = 'La merma tolerada debe ser mayor o igual a 0%.');
      return;
    }

    setState(() {
      _validationError = null;
      _isSaving = true;
    });

    // Regla MVP `rounding = none`: precisión exacta a 2 decimales (centavos)
    final exactPrice = (parsedPrice * 100).round() / 100.0;
    final exactSalePrice = (parsedSalePrice * 100).round() / 100.0;
    final exactShrinkage = (_shrinkagePct * 10).round() / 10.0;
    final finalDescription = _descCtrl.text.trim().isEmpty
        ? _selectedQuality
        : _descCtrl.text.trim();

    final categoryForCatalog = _selectedCategory == 'Ferrosos'
        ? 'Ferroso'
        : (_selectedCategory == 'Aleaciones' ? 'Aleaciones' : 'No Ferroso');

    try {
      await widget.onSave(
        MaterialFormResult(
          isNewRecord: !_isEditMode,
          code: code,
          name: name,
          description: finalDescription,
          materialType: _selectedMetalType,
          classificationLabel: categoryForCatalog,
          qualityGrade: _selectedQuality,
          pricePerKg: exactPrice,
          salePricePerKg: exactSalePrice,
          defaultShrinkagePct: exactShrinkage,
          isActive: _isActive,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        final String message;
        if (e is FormatException && e.message.isNotEmpty) {
          message = e.message;
        } else if (e.toString().toLowerCase().contains('unique')) {
          message = 'El código SKU "$code" ya existe. Usa un código diferente.';
        } else {
          message = 'No se pudo guardar el material. Verifica los datos.';
        }
        setState(() {
          _isSaving = false;
          _validationError = message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxHeight = MediaQuery.of(context).size.height * 0.90;

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 8, 12, bottomInset + 12),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfacePure,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.borderWarm, width: 1),
            boxShadow: const [AppShadows.cardDark],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Top Grab Handle ───────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 4),
                child: Container(
                  width: 40,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.borderWarm,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),

              // ── Modal Header ──────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.borderWarm.withValues(alpha: 0.70),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  _isEditMode
                                      ? 'Editar Material'
                                      : 'Registrar Material',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.brandDarkSurface,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Selector tipo pill Modo (Edición / Nuevo)
                              Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: AppColors.brandYellowLight,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppColors.brandYellow.withValues(alpha: 0.40),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildModePill(
                                      label: 'Edición',
                                      selected: _isEditMode,
                                      enabled: widget.isEdit,
                                      onTap: () => _switchMode(true),
                                    ),
                                    _buildModePill(
                                      label: 'Nuevo',
                                      selected: !_isEditMode,
                                      enabled: true,
                                      onTap: () => _switchMode(false),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Catálogo Oficial de Metales y Reciclables',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.brandMuted,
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
                        decoration: BoxDecoration(
                          color: AppColors.scaffoldBackground,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.borderWarm),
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
              ),

              // Banner de error de validación fijo (siempre visible, sin recortes)
              if (_validationError != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.errorBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.30),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 17,
                          color: AppColors.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _validationError!,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // ── Contenido Scrollable del Modal ────────────────────────────
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Card de Vista Previa del Material (Navy Profundo #1D2B4F)
                      _buildPreviewCard(),
                      const SizedBox(height: 12),

                      // 1. Identificación y Clasificación
                      _buildSectionCard(
                        icon: Icons.label_rounded,
                        title: '1. IDENTIFICACIÓN Y CLASIFICACIÓN',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Grid 4:8 — Código SKU y Nombre Comercial
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _buildFieldLabel('CÓDIGO SKU'),
                                      const SizedBox(height: 4),
                                      _buildCleanInput(
                                        controller: _codeCtrl,
                                        hint: 'MAT-CU-01',
                                        textCapitalization:
                                            TextCapitalization.characters,
                                        isBold: true,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 8,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _buildFieldLabel('NOMBRE COMERCIAL'),
                                      const SizedBox(height: 4),
                                      _buildCleanInput(
                                        controller: _nameCtrl,
                                        hint: 'Ej. Cobre de 1ra - Milberry',
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Categoría Principal (3 chips en grid)
                            _buildFieldLabel('CATEGORÍA PRINCIPAL'),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildCategoryChip(
                                    label: 'No Ferrosos',
                                    icon: Icons.science_rounded,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _buildCategoryChip(
                                    label: 'Ferrosos',
                                    icon: Icons.hardware_rounded,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _buildCategoryChip(
                                    label: 'Aleaciones',
                                    icon: Icons.layers_rounded,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Metal Base (requerido por catálogo SQLite)
                            _buildFieldLabel('METAL BASE'),
                            const SizedBox(height: 6),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _buildMetalPill('cobre', 'Cobre', 'Cu'),
                                  const SizedBox(width: 6),
                                  _buildMetalPill('bronce', 'Bronce', 'Br'),
                                  const SizedBox(width: 6),
                                  _buildMetalPill('aluminio', 'Aluminio', 'Al'),
                                  const SizedBox(width: 6),
                                  _buildMetalPill('acero', 'Acero', 'Fe'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Grado de Calidad (pills seleccionables)
                            _buildFieldLabel('GRADO DE CALIDAD'),
                            const SizedBox(height: 6),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _qualityGrades.map((grade) {
                                  final selected = _selectedQuality == grade;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedQuality = grade;
                                          if (_descCtrl.text.trim().isEmpty ||
                                              _qualityGrades.contains(
                                                _descCtrl.text.trim(),
                                              )) {
                                            _descCtrl.text = grade;
                                          }
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? AppColors.brandDarkSurface
                                              : AppColors.surfacePure,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: selected
                                                ? AppColors.brandDarkSurface
                                                : AppColors.borderWarm,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (selected) ...[
                                              const Icon(
                                                Icons.verified_rounded,
                                                size: 13,
                                                color: AppColors.brandYellow,
                                              ),
                                              const SizedBox(width: 4),
                                            ],
                                            Text(
                                              grade,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: selected
                                                    ? FontWeight.w700
                                                    : FontWeight.w600,
                                                color: selected
                                                    ? Colors.white
                                                    : AppColors.brandMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 2. Precio y Tolerancia de Merma
                      _buildSectionCard(
                        icon: Icons.payments_rounded,
                        title: '2. PRECIO Y TOLERANCIA DE MERMA',
                        trailingBadge: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD1FAE5),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: const Color(0xFF6EE7B7)),
                          ),
                          child: const Text(
                            'Exacto • 2 dec.',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF065F46),
                            ),
                          ),
                        ),
                        child: Column(
                          children: [
                            // 2 columnas: Compra Báscula + Unidad Base MVP
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfacePure,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.borderWarm,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: const [
                                            Flexible(
                                              child: Text(
                                                'COMPRA BÁSCULA',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.brandMuted,
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              'MXN/kg',
                                              style: TextStyle(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.brandYellowDeep,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Text(
                                              '\$',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    AppColors.brandDarkSurface,
                                              ),
                                            ),
                                            const SizedBox(width: 2),
                                            Expanded(
                                              child: TextField(
                                                controller: _priceCtrl,
                                                keyboardType: const TextInputType
                                                    .numberWithOptions(
                                                  decimal: true,
                                                ),
                                                inputFormatters: [
                                                  FilteringTextInputFormatter
                                                      .allow(
                                                    RegExp(r'^\d*\.?\d{0,2}'),
                                                  ),
                                                ],
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors
                                                      .brandDarkSurface,
                                                ),
                                                decoration: const InputDecoration(
                                                  isDense: true,
                                                  filled: false,
                                                  contentPadding:
                                                      EdgeInsets.zero,
                                                  border: InputBorder.none,
                                                  enabledBorder:
                                                      InputBorder.none,
                                                  focusedBorder:
                                                      InputBorder.none,
                                                  hintText: '0.00',
                                                  hintStyle: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                    color: Color(0xFFCBD5E1),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        const Text(
                                          'Costo directo al vendedor',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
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
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfacePure,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.borderWarm,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: const [
                                            Flexible(
                                              child: Text(
                                                'UNIDAD BASE',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.brandMuted,
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              'SQLite',
                                              style: TextStyle(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.brandMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 5),
                                        const FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            'Kilogramo (kg)',
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.brandDarkSurface,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          'Sin redondeo (none)',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.success,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            // Precio de Venta / kg (usado en cortes de entrega a fundición)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0FDF4),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFBBF7D0),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'PRECIO DE VENTA (ENTREGAS)',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF166534),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'MXN/kg',
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF15803D),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Text(
                                        '\$',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF14532D),
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      Expanded(
                                        child: TextField(
                                          controller: _salePriceCtrl,
                                          onChanged: (_) => setState(() {}),
                                          keyboardType: const TextInputType
                                              .numberWithOptions(decimal: true),
                                          inputFormatters: [
                                            FilteringTextInputFormatter.allow(
                                              RegExp(r'^\d*\.?\d{0,2}'),
                                            ),
                                          ],
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF14532D),
                                          ),
                                          decoration: const InputDecoration(
                                            isDense: true,
                                            filled: false,
                                            contentPadding: EdgeInsets.zero,
                                            border: InputBorder.none,
                                            enabledBorder: InputBorder.none,
                                            focusedBorder: InputBorder.none,
                                            hintText: '0.00',
                                            hintStyle: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF86EFAC),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Builder(
                                    builder: (_) {
                                      final buy = double.tryParse(
                                            _priceCtrl.text
                                                .trim()
                                                .replaceAll(',', ''),
                                          ) ??
                                          0.0;
                                      final sell = double.tryParse(
                                            _salePriceCtrl.text
                                                .trim()
                                                .replaceAll(',', ''),
                                          ) ??
                                          0.0;
                                      final lowMargin =
                                          sell > 0 && buy > 0 && sell <= buy;
                                      return Text(
                                        lowMargin
                                            ? 'Aviso: el precio de venta es menor o igual al de compra.'
                                            : 'Tarifa propuesta en cortes de entrega a fundición',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: lowMargin
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: lowMargin
                                              ? const Color(0xFFD97706)
                                              : const Color(0xFF166534),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Slider de Merma Tolerada (0.0% a 10.0%)
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.surfacePure,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.borderWarm),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Merma Tolerada (Predeterminada)',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    AppColors.brandDarkSurface,
                                              ),
                                            ),
                                            SizedBox(height: 2),
                                            Text(
                                              'Se propone automáticamente en compras',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.brandMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.brandYellowLight,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: AppColors.brandYellow
                                                .withValues(alpha: 0.50),
                                          ),
                                        ),
                                        child: Text(
                                          '${_shrinkagePct.toStringAsFixed(1)}%',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.brandYellowDeep,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Text(
                                        '0.0%',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.brandMuted,
                                        ),
                                      ),
                                      Expanded(
                                        child: SliderTheme(
                                          data: SliderTheme.of(context).copyWith(
                                            activeTrackColor:
                                                AppColors.brandYellow,
                                            inactiveTrackColor:
                                                AppColors.borderWarm,
                                            thumbColor: AppColors.brandYellow,
                                            overlayColor: AppColors.brandYellow
                                                .withValues(alpha: 0.18),
                                            trackHeight: 5,
                                            thumbShape:
                                                const RoundSliderThumbShape(
                                              enabledThumbRadius: 8,
                                            ),
                                          ),
                                          child: Slider(
                                            value: _shrinkagePct,
                                            min: 0.0,
                                            max: 10.0,
                                            divisions: 100,
                                            onChanged: (v) {
                                              setState(() => _shrinkagePct = v);
                                            },
                                          ),
                                        ),
                                      ),
                                      const Text(
                                        '10.0%',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.brandMuted,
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
                      const SizedBox(height: 12),

                      // 3. Descripción y Estado en Catálogo
                      _buildSectionCard(
                        icon: Icons.description_rounded,
                        title: '3. DESCRIPCIÓN Y ESTADO EN CATÁLOGO',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('DESCRIPCIÓN / PUREZA (OPCIONAL)'),
                            const SizedBox(height: 4),
                            _buildCleanInput(
                              controller: _descCtrl,
                              hint: 'Ej. Calidad industrial pura sin barniz',
                              maxLines: 2,
                            ),
                            const SizedBox(height: 10),

                            // Switch Interactivo: Material Activo en Catálogo (`is_active`)
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.surfacePure,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.borderWarm),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: AppColors.brandYellowLight,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.inventory_2_rounded,
                                        size: 18,
                                        color: AppColors.brandYellowDeep,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Material activo en catálogo',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.brandDarkSurface,
                                          ),
                                        ),
                                        Text(
                                          'Disponible para compras, listas e inventario',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.brandMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () =>
                                        setState(() => _isActive = !_isActive),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 180),
                                      width: 44,
                                      height: 24,
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: _isActive
                                            ? AppColors.brandDarkSurface
                                            : const Color(0xFFCBD5E1),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: AnimatedAlign(
                                        duration:
                                            const Duration(milliseconds: 180),
                                        alignment: _isActive
                                            ? Alignment.centerRight
                                            : Alignment.centerLeft,
                                        child: Container(
                                          width: 20,
                                          height: 20,
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            boxShadow: [AppShadows.soft],
                                          ),
                                        ),
                                      ),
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

              // ── Botones de Acción Fijos en el Pie ─────────────────────────
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                decoration: BoxDecoration(
                  color: AppColors.surfacePure,
                  border: Border(
                    top: BorderSide(
                      color: AppColors.borderWarm.withValues(alpha: 0.70),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    // Cancelar (1/3)
                    Expanded(
                      flex: 1,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.surfacePure,
                          foregroundColor: AppColors.brandDarkSurface,
                          side: const BorderSide(color: AppColors.borderWarm),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text(
                          'Cancelar',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Guardar Material Prominente en Ámbar Dorado (2/3)
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandYellow,
                          foregroundColor: AppColors.brandDarkSurface,
                          elevation: 2,
                          shadowColor:
                              AppColors.brandYellow.withValues(alpha: 0.45),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: AppColors.brandYellowDeep
                                  .withValues(alpha: 0.30),
                            ),
                          ),
                        ),
                        onPressed: _isSaving ? null : _handleSubmit,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_isSaving)
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.brandDarkSurface,
                                ),
                              )
                            else
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 18,
                                color: AppColors.brandDarkSurface,
                              ),
                            const SizedBox(width: 6),
                            Text(
                              _isSaving
                                  ? 'Guardando...'
                                  : (_isEditMode
                                      ? 'Actualizar Material'
                                      : 'Guardar Material'),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandDarkSurface,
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
        ),
      ),
    );
  }

  // ── Tarjeta de Vista Previa Navy (#1D2B4F) ─────────────────────────────────
  Widget _buildPreviewCard() {
    final skuText = _codeCtrl.text.trim().isEmpty
        ? 'MAT-SIN-SKU'
        : _codeCtrl.text.trim().toUpperCase();
    final nameText = _nameCtrl.text.trim().isEmpty
        ? 'Nuevo Material Reciclable'
        : _nameCtrl.text.trim();
    final descText = _descCtrl.text.trim().isEmpty
        ? '$_selectedCategory • $_selectedQuality'
        : _descCtrl.text.trim();
    final metalVisual = _resolveMetalVisual(_selectedMetalType);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.brandDark,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [AppShadows.cardDark],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Accent glow decorativo inferior derecho
          Positioned(
            right: -20,
            bottom: -20,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.brandYellow.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // Emblema local del metal (100% offline, sin Image.network)
                SizedBox(
                  width: 68,
                  height: 68,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              metalVisual.accent.withValues(alpha: 0.35),
                              AppColors.brandDarkSurface,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.brandYellow.withValues(alpha: 0.70),
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            metalVisual.icon,
                            size: 30,
                            color: AppColors.brandYellow,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppColors.brandYellow,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.brandDark,
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              metalVisual.symbol,
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandDarkSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'SKU: $skuText',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandYellow,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: _isActive
                                  ? const Color(0xFF34D399)
                                  : const Color(0xFFFBBF24),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _isActive ? 'Catálogo Activo' : 'Inactivo',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: _isActive
                                  ? const Color(0xFF34D399)
                                  : const Color(0xFFFBBF24),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        nameText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        descText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFCBD5E1),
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

  Widget _buildModePill({
    required String label,
    required bool selected,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandYellow : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
            color: selected
                ? AppColors.brandDarkSurface
                : (enabled
                    ? AppColors.brandMuted
                    : AppColors.brandMuted.withValues(alpha: 0.45)),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    Widget? trailingBadge,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderWarm, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.brandYellow),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandDarkSurface,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              if (trailingBadge != null) ...[
                const SizedBox(width: 6),
                trailingBadge,
              ],
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: AppColors.brandMuted,
        letterSpacing: 0.4,
      ),
    );
  }

  Widget _buildCleanInput({
    required TextEditingController controller,
    required String hint,
    TextCapitalization textCapitalization = TextCapitalization.none,
    bool isBold = false,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      textCapitalization: textCapitalization,
      maxLines: maxLines,
      style: TextStyle(
        fontSize: 12,
        fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
        color: AppColors.brandDarkSurface,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.surfacePure,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 11,
          vertical: 10,
        ),
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: AppColors.brandMuted.withValues(alpha: 0.65),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderWarm, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.brandYellow, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildCategoryChip({
    required String label,
    required IconData icon,
  }) {
    final selected = _selectedCategory == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = label;
          if (label == 'Ferrosos') {
            _selectedMetalType = 'acero';
          } else if (_selectedMetalType == 'acero') {
            _selectedMetalType = 'cobre';
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandYellow : AppColors.surfacePure,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.brandYellowDeep.withValues(alpha: 0.30)
                : AppColors.borderWarm,
          ),
          boxShadow: selected ? const [AppShadows.soft] : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected
                  ? AppColors.brandDarkSurface
                  : AppColors.brandMuted,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected
                      ? AppColors.brandDarkSurface
                      : AppColors.brandMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetalPill(String typeKey, String label, String symbol) {
    final selected = _selectedMetalType == typeKey;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMetalType = typeKey;
          if (typeKey == 'acero') {
            _selectedCategory = 'Ferrosos';
          } else if (_selectedCategory == 'Ferrosos') {
            _selectedCategory = 'No Ferrosos';
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandYellowLight : AppColors.surfacePure,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.brandYellow : AppColors.borderWarm,
            width: selected ? 1.2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              symbol,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: selected
                    ? AppColors.brandYellowDeep
                    : AppColors.brandMuted,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected
                    ? AppColors.brandDarkSurface
                    : AppColors.brandMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  _MetalVisualMeta _resolveMetalVisual(String type) {
    switch (type.toLowerCase()) {
      case 'cobre':
        return const _MetalVisualMeta(
          icon: Icons.view_in_ar_rounded,
          symbol: 'Cu',
          accent: AppColors.colorCobre,
        );
      case 'bronce':
        return const _MetalVisualMeta(
          icon: Icons.hardware_rounded,
          symbol: 'Br',
          accent: AppColors.colorBronce,
        );
      case 'aluminio':
        return const _MetalVisualMeta(
          icon: Icons.architecture_rounded,
          symbol: 'Al',
          accent: Color(0xFF60A5FA),
        );
      case 'acero':
      default:
        return const _MetalVisualMeta(
          icon: Icons.construction_rounded,
          symbol: 'Fe',
          accent: AppColors.colorAcero,
        );
    }
  }
}

class _MetalVisualMeta {
  final IconData icon;
  final String symbol;
  final Color accent;

  const _MetalVisualMeta({
    required this.icon,
    required this.symbol,
    required this.accent,
  });
}
