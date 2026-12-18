import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';

/// Opción ligera de lista base disponible para clonar en el Paso 1.
class PriceListSourceOption {
  final String id;
  final String folio;
  final String name;
  final bool isDefault;
  final Map<String, int> pricesPerKgCents;

  const PriceListSourceOption({
    required this.id,
    required this.folio,
    required this.name,
    required this.isDefault,
    required this.pricesPerKgCents,
  });
}

/// Resultado devuelto por [PriceListStep1Modal].
class PriceListStep1Result {
  final bool continueToPriceEditor;
  final bool saveAsDraft;
  final String folio;
  final String name;
  final String description;
  final String? clonedFromFolio;
  final bool setAsDefault;
  final Map<String, int> initialPricesPerKgCents;

  const PriceListStep1Result({
    required this.continueToPriceEditor,
    required this.saveAsDraft,
    required this.folio,
    required this.name,
    required this.description,
    required this.clonedFromFolio,
    required this.setAsDefault,
    required this.initialPricesPerKgCents,
  });
}

/// Ventana modal Paso 1 de 3 — Crear / Editar Lista de Precios (Kinetic Amber MVP v1.0).
/// Respeta estrictamente el alcance MVP v1.0:
/// - 100% offline, precios en centavos enteros (`rounding = none`)
/// - Clonación independiente con ajuste porcentual opcional
/// - Integridad de única lista predeterminada activa (`is_default = 1`)
/// - Sin sincronización a básculas/POS, sin sucursales, sin CSV/Excel externo
class PriceListStep1Modal extends StatefulWidget {
  final bool isEdit;
  final String initialFolio;
  final String initialName;
  final String initialDescription;
  final bool initialIsDefault;
  final Map<String, int>? existingPricesCents;
  final Map<String, int>? defaultBasePricesCents;
  final int? previewReferenceCents;
  final List<PriceListSourceOption> availableSources;
  final Future<void> Function(PriceListStep1Result result) onComplete;

  const PriceListStep1Modal({
    super.key,
    required this.isEdit,
    required this.initialFolio,
    required this.initialName,
    required this.initialDescription,
    required this.initialIsDefault,
    this.existingPricesCents,
    this.defaultBasePricesCents,
    this.previewReferenceCents,
    required this.availableSources,
    required this.onComplete,
  });

  static Future<void> show(
    BuildContext context, {
    required bool isEdit,
    required String initialFolio,
    required String initialName,
    required String initialDescription,
    required bool initialIsDefault,
    Map<String, int>? existingPricesCents,
    Map<String, int>? defaultBasePricesCents,
    int? previewReferenceCents,
    required List<PriceListSourceOption> availableSources,
    required Future<void> Function(PriceListStep1Result result) onComplete,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.brandDarkSurface.withValues(alpha: 0.48),
      builder: (_) => PriceListStep1Modal(
        isEdit: isEdit,
        initialFolio: initialFolio,
        initialName: initialName,
        initialDescription: initialDescription,
        initialIsDefault: initialIsDefault,
        existingPricesCents: existingPricesCents,
        defaultBasePricesCents: defaultBasePricesCents,
        previewReferenceCents: previewReferenceCents,
        availableSources: availableSources,
        onComplete: onComplete,
      ),
    );
  }

  @override
  State<PriceListStep1Modal> createState() => _PriceListStep1ModalState();
}

class _PriceListStep1ModalState extends State<PriceListStep1Modal> {

  static const List<String> _profiles = [
    'Público General / Mostrador',
    'Proveedores Industriales / Mayoreo',
    'Tarifa Alterna / Contingencia',
  ];

  late TextEditingController _nameCtrl;
  late TextEditingController _folioCtrl;

  bool _useCloneMethod = true;
  String? _selectedSourceId;
  double _globalAdjustPct = 0.0; // -5.0% a +5.0%
  String _selectedProfile = _profiles.first;
  late DateTime _startDate;
  late DateTime _endDate;
  late bool _setAsDefault;

  bool _isSubmitting = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName);
    _folioCtrl = TextEditingController(text: widget.initialFolio);
    _setAsDefault = widget.initialIsDefault;

    final now = DateTime.now();
    _startDate = now;
    _endDate = now.add(const Duration(days: 60));

    if (widget.availableSources.isNotEmpty) {
      final defaultSrc =
          widget.availableSources.where((s) => s.isDefault).firstOrNull;
      _selectedSourceId = (defaultSrc ?? widget.availableSources.first).id;
    } else {
      _useCloneMethod = false;
    }

    if (widget.isEdit) {
      _useCloneMethod = false;
      final descLower = widget.initialDescription.toLowerCase();
      if (descLower.contains('mayor') || descLower.contains('industr')) {
        _selectedProfile = _profiles[1];
      } else if (descLower.contains('conting') || descLower.contains('altern')) {
        _selectedProfile = _profiles[2];
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _folioCtrl.dispose();
    super.dispose();
  }

  PriceListSourceOption? get _selectedSource {
    if (_selectedSourceId == null) return null;
    return widget.availableSources
        .where((s) => s.id == _selectedSourceId)
        .firstOrNull;
  }

  Map<String, int> _computePricesCents() {
    if (widget.isEdit && widget.existingPricesCents != null) {
      return Map<String, int>.from(widget.existingPricesCents!);
    }
    if (!_useCloneMethod || _selectedSource == null) {
      return Map<String, int>.from(
        widget.defaultBasePricesCents ?? const {},
      );
    }
    final factor = 1.0 + (_globalAdjustPct / 100.0);
    return _selectedSource!.pricesPerKgCents.map((key, cents) {
      final adjusted = (cents * factor).round();
      return MapEntry(key, adjusted < 100 ? 100 : adjusted);
    });
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2032),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 30));
        }
      } else {
        _endDate = picked.isBefore(_startDate) ? _startDate : picked;
      }
    });
  }

  Future<void> _submit({
    required bool continueToEditor,
    required bool asDraft,
  }) async {
    if (_isSubmitting) return;

    final cleanName = _nameCtrl.text.trim();
    final cleanFolio = _folioCtrl.text.trim().toUpperCase();

    if (cleanName.isEmpty) {
      setState(
        () => _validationError = 'Ingresa el nombre de la lista tarifaria.',
      );
      return;
    }
    if (cleanFolio.isEmpty) {
      setState(() => _validationError = 'Ingresa el código LST de la lista.');
      return;
    }

    setState(() {
      _validationError = null;
      _isSubmitting = true;
    });

    final prices = _computePricesCents();
    final description =
        '$_selectedProfile • Vigencia ${DateFormatter.formatDate(_startDate)} - ${DateFormatter.formatDate(_endDate)}';

    try {
      await widget.onComplete(
        PriceListStep1Result(
          continueToPriceEditor: continueToEditor,
          saveAsDraft: asDraft,
          folio: cleanFolio,
          name: cleanName,
          description: description,
          clonedFromFolio:
              (!widget.isEdit && _useCloneMethod) ? _selectedSource?.folio : null,
          setAsDefault: asDraft ? false : _setAsDefault,
          initialPricesPerKgCents: prices,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _validationError = 'No se pudo guardar la configuración de la lista.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxHeight = MediaQuery.of(context).size.height * 0.92;
    final computedPrices = _computePricesCents();
    final previewCopperCents = widget.previewReferenceCents ??
        computedPrices.values.firstOrNull ??
        0;
    final pctSign = _globalAdjustPct > 0 ? '+' : '';
    final pctLabel = '$pctSign${_globalAdjustPct.toStringAsFixed(1)}% s/Base';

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
              // ── Drag Handle & Modal Header ────────────────────────────────
              Container(
                color: const Color(0xFFF4F7FD),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD5C4AF).withValues(alpha: 0.70),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                                  color: AppColors.brandYellowLight,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: AppColors.brandYellowDeep,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      widget.isEdit
                                          ? '#${widget.initialFolio} • Configuración'
                                          : '#NVA-LISTA • Configuración',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF684600),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                widget.isEdit
                                    ? 'Configurar Lista de Precios'
                                    : 'Crear Nueva Lista de Precios',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandDarkSurface,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'Define la estructura tarifaria para compra de metales en patio (centavos exactos, sin redondeo).',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.brandMuted,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE2E8F0),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 19,
                              color: AppColors.brandDarkSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Visual Divider Gradient Accent Line ───────────────────────
              Container(
                height: 4,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.brandYellow,
                      Color(0xFF49D867),
                      Color(0xFFC3D0FE),
                    ],
                  ),
                ),
              ),

              if (_validationError != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.errorBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.30),
                      ),
                    ),
                    child: Text(
                      _validationError!,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ),

              // ── Scrollable Form Body ──────────────────────────────────────
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // ── Sección 1: Método de Creación (Paso 1 de 3) ───────
                      if (!widget.isEdit) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.account_tree_rounded,
                                  size: 18,
                                  color: AppColors.brandYellowDeep,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Método de Creación',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.brandDarkSurface,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD1FAE5),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'Paso 1 de 3',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF065F46),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Card Option A: Duplicar lista existente
                        GestureDetector(
                          onTap: widget.availableSources.isNotEmpty
                              ? () => setState(() => _useCloneMethod = true)
                              : null,
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 160),
                            opacity: _useCloneMethod ? 1.0 : 0.72,
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: _useCloneMethod
                                    ? AppColors.brandYellowLight
                                        .withValues(alpha: 0.55)
                                    : const Color(0xFFF4F7FD),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _useCloneMethod
                                      ? AppColors.brandYellow
                                      : AppColors.borderWarm,
                                  width: _useCloneMethod ? 1.3 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: const BoxDecoration(
                                          color: AppColors.brandYellow,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.content_copy_rounded,
                                          size: 18,
                                          color: AppColors.brandDarkSurface,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Wrap(
                                              spacing: 6,
                                              runSpacing: 4,
                                              crossAxisAlignment:
                                                  WrapCrossAlignment.center,
                                              children: [
                                                const Text(
                                                  'Duplicar lista existente',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w800,
                                                    color: AppColors
                                                        .brandDarkSurface,
                                                  ),
                                                ),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors
                                                        .brandYellowDeep,
                                                    borderRadius:
                                                        BorderRadius.circular(5),
                                                  ),
                                                  child: const Text(
                                                    'Recomendado',
                                                    style: TextStyle(
                                                      fontSize: 9.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 2),
                                            const Text(
                                              'Clona materiales y tarifas en centavos de una lista vigente.',
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: AppColors.brandMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      _buildRadioIndicator(_useCloneMethod),
                                    ],
                                  ),

                                  if (_useCloneMethod &&
                                      widget.availableSources.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfacePure,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: AppColors.borderWarm,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Lista base de origen:',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.brandMuted,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF4F7FD),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: DropdownButtonHideUnderline(
                                              child: DropdownButton<String>(
                                                value: _selectedSourceId,
                                                isExpanded: true,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors
                                                      .brandDarkSurface,
                                                ),
                                                items: widget.availableSources
                                                    .map(
                                                      (src) => DropdownMenuItem(
                                                        value: src.id,
                                                        child: Text(
                                                          '${src.folio} • ${src.name}${src.isDefault ? ' (Activa)' : ''}',
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                    )
                                                    .toList(),
                                                onChanged: (v) {
                                                  if (v != null) {
                                                    setState(() =>
                                                        _selectedSourceId = v);
                                                  }
                                                },
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 10),

                                          // Ajuste porcentual global inicial (-5% a +5%)
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              const Text(
                                                'Ajuste porcentual global inicial:',
                                                style: TextStyle(
                                                  fontSize: 10.5,
                                                  color: AppColors.brandMuted,
                                                ),
                                              ),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 7,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: _globalAdjustPct > 0
                                                      ? const Color(0xFFD1FAE5)
                                                      : (_globalAdjustPct < 0
                                                          ? AppColors.errorBg
                                                          : const Color(
                                                              0xFFE2E8F0)),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  pctLabel,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w800,
                                                    color: _globalAdjustPct > 0
                                                        ? AppColors.success
                                                        : (_globalAdjustPct < 0
                                                            ? AppColors.error
                                                            : AppColors
                                                                .brandMuted),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              const Text(
                                                '-5%',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.brandMuted,
                                                ),
                                              ),
                                              Expanded(
                                                child: SliderTheme(
                                                  data: SliderTheme.of(context)
                                                      .copyWith(
                                                    activeTrackColor: AppColors
                                                        .brandYellowDeep,
                                                    inactiveTrackColor:
                                                        AppColors.borderWarm,
                                                    thumbColor: AppColors
                                                        .brandYellowDeep,
                                                    trackHeight: 5,
                                                  ),
                                                  child: Slider(
                                                    value: _globalAdjustPct,
                                                    min: -5.0,
                                                    max: 5.0,
                                                    divisions: 20,
                                                    onChanged: (v) => setState(
                                                      () =>
                                                          _globalAdjustPct = v,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const Text(
                                                '+5%',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.brandMuted,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const Text(
                                            'Afecta todos los metales al clonar. Luego podrás calibrar cada material por kg.',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontStyle: FontStyle.italic,
                                              color: AppColors.brandMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Card Option B: Crear lista en blanco
                        GestureDetector(
                          onTap: () => setState(() => _useCloneMethod = false),
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 160),
                            opacity: !_useCloneMethod ? 1.0 : 0.72,
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: !_useCloneMethod
                                    ? AppColors.brandYellowLight
                                        .withValues(alpha: 0.55)
                                    : const Color(0xFFF4F7FD),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: !_useCloneMethod
                                      ? AppColors.brandYellow
                                      : AppColors.borderWarm,
                                  width: !_useCloneMethod ? 1.3 : 1,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFDAE3F5),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.note_add_rounded,
                                      size: 18,
                                      color: Color(0xFF505D84),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Crear lista en blanco',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.brandDarkSurface,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Comienza con tarifas base y captura manualmente cada precio por kg.',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.brandMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  _buildRadioIndicator(!_useCloneMethod),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],

                      // ── Sección 2: Identificación y Destino ───────────────
                      const Row(
                        children: [
                          Icon(
                            Icons.edit_note_rounded,
                            size: 19,
                            color: AppColors.brandYellowDeep,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Identificación y Destino',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandDarkSurface,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      _buildLabel('Nombre de la lista tarifaria *'),
                      const SizedBox(height: 4),
                      TextField(
                        controller: _nameCtrl,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brandDarkSurface,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: true,
                          fillColor: const Color(0xFFF4F7FD),
                          prefixIcon: const Icon(
                            Icons.sell_rounded,
                            size: 18,
                            color: AppColors.brandMuted,
                          ),
                          hintText: 'Ej. Tarifario Metales Patio Q4',
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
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
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Código LST *'),
                                const SizedBox(height: 4),
                                TextField(
                                  controller: _folioCtrl,
                                  readOnly: widget.isEdit,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brandDarkSurface,
                                  ),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    filled: true,
                                    fillColor: const Color(0xFFF4F7FD),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 11,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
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
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Moneda base'),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 11,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF4F7FD),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'MXN (\$ / kg)',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.brandDarkSurface,
                                        ),
                                      ),
                                      Icon(
                                        Icons.lock_rounded,
                                        size: 16,
                                        color: AppColors.brandMuted,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      _buildLabel('Tipo de Lista / Perfil de Proveedor:'),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _profiles.map((profile) {
                          final selected = _selectedProfile == profile;
                          final icon = profile.contains('General')
                              ? Icons.point_of_sale_rounded
                              : (profile.contains('Industriales')
                                  ? Icons.precision_manufacturing_rounded
                                  : Icons.warning_amber_rounded);
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedProfile = profile),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? const Color(0xFFDAE2FF)
                                    : const Color(0xFFE6EEFF),
                                borderRadius: BorderRadius.circular(999),
                                border: selected
                                    ? Border.all(
                                        color: const Color(0xFF505D84)
                                            .withValues(alpha: 0.40),
                                      )
                                    : null,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    icon,
                                    size: 15,
                                    color: selected
                                        ? AppColors.brandDarkSurface
                                        : AppColors.brandMuted,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    profile,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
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
                      const SizedBox(height: 18),

                      // ── Sección 3: Vigencia Operativa ─────────────────────
                      const Row(
                        children: [
                          Icon(
                            Icons.calendar_month_rounded,
                            size: 18,
                            color: AppColors.brandYellowDeep,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Vigencia Operativa',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandDarkSurface,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: _buildDateBox(
                              label: 'Fecha de Inicio',
                              dateText: DateFormatter.formatDate(_startDate),
                              icon: Icons.play_circle_rounded,
                              iconColor: AppColors.brandYellowDeep,
                              onTap: () => _pickDate(isStart: true),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildDateBox(
                              label: 'Fecha de Vencimiento',
                              dateText: DateFormatter.formatDate(_endDate),
                              icon: Icons.event_busy_rounded,
                              iconColor: const Color(0xFF505D84),
                              onTap: () => _pickDate(isStart: false),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Master Default Switch Card
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F7FD),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: const BoxDecoration(
                                color: AppColors.brandYellow,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.bolt_rounded,
                                size: 19,
                                color: AppColors.brandDarkSurface,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Establecer como Lista Principal / Default',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Reemplaza la tarifa predeterminada activa y se propone automáticamente en nuevas compras (caja única).',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.brandMuted,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Switch(
                              value: _setAsDefault,
                              activeThumbColor: Colors.white,
                              activeTrackColor: AppColors.success,
                              onChanged: (v) =>
                                  setState(() => _setAsDefault = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Sección 4: Resumen Preliminar (Navy #141E38) ──────
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.brandDarkSurface,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [AppShadows.cardDark],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.insights_rounded,
                                      size: 19,
                                      color: AppColors.brandYellow,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Resumen de Nueva Lista',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Text(
                                    'PRELIMINAR',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brandYellow,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildSummaryTile(
                                    label: 'CATÁLOGO',
                                    value: '${computedPrices.length}',
                                    subtext: _useCloneMethod
                                        ? 'Clonados'
                                        : 'Materiales base',
                                    subColor: const Color(0xFF53E16F),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _buildSummaryTile(
                                    label: 'COBRE 1ª REF.',
                                    value: NumberFormatter.formatCurrency(
                                      previewCopperCents / 100.0,
                                    ),
                                    subtext: _useCloneMethod
                                        ? pctLabel
                                        : 'Tarifa base',
                                    subColor: AppColors.brandYellow,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _buildSummaryTile(
                                    label: 'REDONDEO',
                                    value: 'Exacto',
                                    valueColor: const Color(0xFF72FE88),
                                    subtext: '2 dec. (none)',
                                    subColor: const Color(0xFFCBD5E1),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.verified_user_rounded,
                                    size: 16,
                                    color: Color(0xFF72FE88),
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Fotografía histórica inmutable: no altera tickets ya pagados.',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Sección 5: Botones de Acción ──────────────────────
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandYellow,
                            foregroundColor: AppColors.brandDarkSurface,
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _isSubmitting
                              ? null
                              : () => _submit(
                                    continueToEditor: true,
                                    asDraft: false,
                                  ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                widget.isEdit
                                    ? 'Guardar y Continuar a Precios'
                                    : 'Crear y Continuar a Edición',
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.arrow_forward_rounded, size: 19),
                            ],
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
                                  backgroundColor: const Color(0xFFE6EEFF),
                                  foregroundColor: AppColors.brandDarkSurface,
                                  side: BorderSide.none,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: _isSubmitting
                                    ? null
                                    : () => _submit(
                                          continueToEditor: false,
                                          asDraft: true,
                                        ),
                                icon: const Icon(
                                  Icons.bookmark_border_rounded,
                                  size: 17,
                                ),
                                label: const Text(
                                  'Guardar Borrador',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  backgroundColor: const Color(0xFFF4F7FD),
                                  foregroundColor: AppColors.brandMuted,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: _isSubmitting
                                    ? null
                                    : () => Navigator.of(context).pop(),
                                child: const Text(
                                  'Cancelar',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadioIndicator(bool selected) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: selected ? AppColors.brandYellowDeep : const Color(0xFFDAE3F5),
        shape: BoxShape.circle,
      ),
      child: selected
          ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
          : null,
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        color: AppColors.brandMuted,
      ),
    );
  }

  Widget _buildDateBox({
    required String label,
    required String dateText,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F7FD),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(icon, size: 17, color: iconColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    dateText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandDarkSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryTile({
    required String label,
    required String value,
    Color valueColor = Colors.white,
    required String subtext,
    required Color subColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: Color(0xFFCBD5E1),
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: valueColor,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtext,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: subColor,
            ),
          ),
        ],
      ),
    );
  }
}
