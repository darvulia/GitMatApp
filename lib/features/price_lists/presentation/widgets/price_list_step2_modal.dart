import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/number_formatter.dart';

/// Acción seleccionada por el usuario al salir de [PriceListStep2Modal].
enum PriceListStep2Action {
  continueToStep3,
  backToStep1,
  saveDraft,
}

/// Resultado devuelto por [PriceListStep2Modal].
class PriceListStep2Result {
  final PriceListStep2Action action;
  final Map<String, int> calibratedPricesCents;
  final Map<String, int> calibratedSalePricesCents;

  const PriceListStep2Result({
    required this.action,
    required this.calibratedPricesCents,
    this.calibratedSalePricesCents = const {},
  });
}

/// Ventana modal Paso 2 de 3 — Calibración de Precios (Kinetic Amber MVP v1.0).
/// Respeta estrictamente el alcance MVP v1.0:
/// - Un precio exacto en centavos por material (`price_list_items.price_per_kg_cents`)
/// - Redondeo `none` (2 decimales exactos, sin ajuste comercial)
/// - Ajuste masivo porcentual + calibración individual por material
/// - 100% offline
class PriceListStep2Modal extends StatefulWidget {
  final String folio;
  final String listName;
  final Map<String, int> basePricesCents;
  final Map<String, int> initialPricesCents;
  final Map<String, int> initialSalePricesCents;
  final Future<void> Function(PriceListStep2Result result) onComplete;

  const PriceListStep2Modal({
    super.key,
    required this.folio,
    required this.listName,
    required this.basePricesCents,
    required this.initialPricesCents,
    this.initialSalePricesCents = const {},
    required this.onComplete,
  });

  static Future<void> show(
    BuildContext context, {
    required String folio,
    required String listName,
    required Map<String, int> basePricesCents,
    required Map<String, int> initialPricesCents,
    Map<String, int> initialSalePricesCents = const {},
    required Future<void> Function(PriceListStep2Result result) onComplete,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.brandDarkSurface.withValues(alpha: 0.48),
      builder: (_) => PriceListStep2Modal(
        folio: folio,
        listName: listName,
        basePricesCents: basePricesCents,
        initialPricesCents: initialPricesCents,
        initialSalePricesCents: initialSalePricesCents,
        onComplete: onComplete,
      ),
    );
  }

  @override
  State<PriceListStep2Modal> createState() => _PriceListStep2ModalState();
}

class _PriceListStep2ModalState extends State<PriceListStep2Modal> {
  static const List<_CalibrationMaterialMeta> _catalogMaterials = [
    _CalibrationMaterialMeta(
      key: 'cobre',
      symbol: 'Cu',
      code: '#CU-01',
      name: 'Cobre 1ra Brillante / Limpio',
      category: 'Metales Rojos',
      filterKey: 'cobre',
      defaultShrinkagePct: 1.2,
      symbolBg: Color(0xFFFFDDAE),
      symbolFg: Color(0xFF281800),
    ),
    _CalibrationMaterialMeta(
      key: 'bronce',
      symbol: 'Br',
      code: '#BR-01',
      name: 'Bronce Limpio (Pieza / Viruta)',
      category: 'Aleaciones',
      filterKey: 'bronce',
      defaultShrinkagePct: 1.8,
      symbolBg: Color(0xFFFDE6B8),
      symbolFg: Color(0xFF684600),
    ),
    _CalibrationMaterialMeta(
      key: 'aluminio',
      symbol: 'Al',
      code: '#AL-01',
      name: 'Aluminio Perfil / Grueso',
      category: 'Metales Ligeros',
      filterKey: 'aluminio',
      defaultShrinkagePct: 2.0,
      symbolBg: Color(0xFFDAE2FF),
      symbolFg: Color(0xFF0A1A3D),
    ),
    _CalibrationMaterialMeta(
      key: 'acero',
      symbol: 'Fe',
      code: '#FE-01',
      name: 'Acero Estructural / Chatarra',
      category: 'Ferrosos',
      filterKey: 'acero',
      defaultShrinkagePct: 4.5,
      symbolBg: Color(0xFFE2E8F0),
      symbolFg: Color(0xFF141E38),
    ),
  ];

  final TextEditingController _searchCtrl = TextEditingController();
  late Map<String, TextEditingController> _priceCtrls;
  late Map<String, TextEditingController> _salePriceCtrls;
  late Map<String, int> _currentPricesCents;
  late Map<String, int> _currentSalePricesCents;

  String _searchQuery = '';
  String _selectedCategory = 'all';
  bool _showMassAdjustPanel = false;
  double _massAdjustPct = 0.0;
  bool _isSubmitting = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _currentPricesCents = {};
    _currentSalePricesCents = {};
    _priceCtrls = {};
    _salePriceCtrls = {};

    for (final mat in _catalogMaterials) {
      final initialCents =
          widget.initialPricesCents[mat.key] ??
          widget.basePricesCents[mat.key] ??
          1000;
      _currentPricesCents[mat.key] = initialCents;
      _priceCtrls[mat.key] = TextEditingController(
        text: (initialCents / 100.0).toStringAsFixed(2),
      );

      final initialSaleCents = widget.initialSalePricesCents[mat.key] ?? 0;
      _currentSalePricesCents[mat.key] = initialSaleCents;
      _salePriceCtrls[mat.key] = TextEditingController(
        text: initialSaleCents > 0
            ? (initialSaleCents / 100.0).toStringAsFixed(2)
            : '',
      );
    }

    // Calcular ajuste porcentual promedio inicial respecto a base
    _massAdjustPct = _computeAverageDeltaPct();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    for (final ctrl in _priceCtrls.values) {
      ctrl.dispose();
    }
    for (final ctrl in _salePriceCtrls.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  double _computeAverageDeltaPct() {
    double sum = 0.0;
    int count = 0;
    for (final mat in _catalogMaterials) {
      final base = widget.basePricesCents[mat.key] ?? 0;
      final curr = _currentPricesCents[mat.key] ?? base;
      if (base > 0) {
        sum += ((curr - base) / base) * 100.0;
        count++;
      }
    }
    return count > 0 ? (sum / count) : 0.0;
  }

  void _applyMassAdjustment(double pct) {
    final factor = 1.0 + (pct / 100.0);
    setState(() {
      _massAdjustPct = pct;
      for (final mat in _catalogMaterials) {
        final base = widget.basePricesCents[mat.key] ?? 1000;
        final adjusted = (base * factor).round();
        final safeCents = adjusted < 100 ? 100 : adjusted;
        _currentPricesCents[mat.key] = safeCents;
        _priceCtrls[mat.key]!.text = (safeCents / 100.0).toStringAsFixed(2);
      }
    });
  }

  void _onSinglePriceChanged(String key, String raw) {
    final parsed = double.tryParse(raw.trim().replaceAll(',', ''));
    if (parsed != null && parsed > 0) {
      setState(() {
        _currentPricesCents[key] = (parsed * 100).round();
        _massAdjustPct = _computeAverageDeltaPct();
      });
    }
  }

  void _onSingleSalePriceChanged(String key, String raw) {
    final cleaned = raw.trim().replaceAll(',', '');
    if (cleaned.isEmpty) {
      setState(() => _currentSalePricesCents[key] = 0);
      return;
    }
    final parsed = double.tryParse(cleaned);
    if (parsed != null && parsed >= 0) {
      setState(() => _currentSalePricesCents[key] = (parsed * 100).round());
    }
  }

  Future<void> _submit(PriceListStep2Action action) async {
    if (_isSubmitting) return;

    final finalPrices = <String, int>{};
    final finalSalePrices = <String, int>{};
    if (action != PriceListStep2Action.backToStep1) {
      for (final mat in _catalogMaterials) {
        final raw = _priceCtrls[mat.key]!.text.trim().replaceAll(',', '');
        final parsed = double.tryParse(raw);
        if (parsed == null || parsed <= 0) {
          setState(
            () => _validationError =
                'Verifica el precio de compra de ${mat.name} (debe ser mayor a \$0.00).',
          );
          return;
        }
        finalPrices[mat.key] = (parsed * 100).round();

        final saleRaw =
            _salePriceCtrls[mat.key]!.text.trim().replaceAll(',', '');
        final parsedSale = saleRaw.isEmpty ? 0.0 : double.tryParse(saleRaw);
        if (parsedSale == null || parsedSale < 0) {
          setState(
            () => _validationError =
                'El precio de venta de ${mat.name} no puede ser negativo.',
          );
          return;
        }
        finalSalePrices[mat.key] = (parsedSale * 100).round();
      }
    } else {
      finalPrices.addAll(_currentPricesCents);
      finalSalePrices.addAll(_currentSalePricesCents);
    }

    setState(() {
      _validationError = null;
      _isSubmitting = true;
    });

    try {
      await widget.onComplete(
        PriceListStep2Result(
          action: action,
          calibratedPricesCents: finalPrices,
          calibratedSalePricesCents: finalSalePrices,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _validationError = 'No se pudieron guardar los precios calibrados.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxHeight = MediaQuery.of(context).size.height * 0.92;

    final query = _searchQuery.toLowerCase().trim();
    final visibleMaterials = _catalogMaterials.where((mat) {
      if (_selectedCategory != 'all' && mat.filterKey != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return mat.name.toLowerCase().contains(query) ||
          mat.code.toLowerCase().contains(query) ||
          mat.category.toLowerCase().contains(query) ||
          mat.symbol.toLowerCase().contains(query);
    }).toList();

    final avgSign = _massAdjustPct > 0.05 ? '+' : '';
    final avgBadge = '$avgSign${_massAdjustPct.toStringAsFixed(1)}%';

    return Padding(
      padding: EdgeInsets.fromLTRB(10, 8, 10, bottomInset + 10),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.scaffoldBackground,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.borderWarm, width: 1),
            boxShadow: const [AppShadows.cardDark],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Drag Handle & Top Bar ─────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Column(
                  children: [
                    Container(
                      width: 48,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDAE3F5),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDAE2FF),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '#${widget.folio}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0A1A3D),
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Paso 2 de 3',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF505D84),
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE6EEFF),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.brandDarkSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Scrollable Body ───────────────────────────────────────────
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title & Subtitle
                      const Text(
                        'Calibración de Precios',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandDarkSurface,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Ajusta los precios exactos en MXN/kg (centavos, sin redondeo) para "${widget.listName}".',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.brandMuted,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Multi-Step Indicator (1. Generales ✓ | 2. Calibración ● | 3. Revisión)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF3FF),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 5,
                                    decoration: BoxDecoration(
                                      color: AppColors.success,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Container(
                                    height: 5,
                                    decoration: BoxDecoration(
                                      color: AppColors.brandYellow,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Container(
                                    height: 5,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFDAE3F5),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: 14,
                                      color: AppColors.success,
                                    ),
                                    SizedBox(width: 3),
                                    Text(
                                      '1. Generales',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: const BoxDecoration(
                                        color: AppColors.brandYellowDeep,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Text(
                                      '2. Calibración',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.brandDarkSurface,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '3. Revisión',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.brandMuted
                                        .withValues(alpha: 0.70),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Global Adjustment Banner (#141E38)
                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: AppColors.brandDarkSurface,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: const [AppShadows.cardDark],
                        ),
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
                                          color: AppColors.brandYellow,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: const Icon(
                                          Icons.tune_rounded,
                                          size: 20,
                                          color: AppColors.brandDarkSurface,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                const Flexible(
                                                  child: Text(
                                                    'Ajuste Masivo Rápido',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                      0xFF49D867,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      5,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    avgBadge,
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: Color(0xFF002107),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 1),
                                            const Text(
                                              'Aplicado sobre catálogo base',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Color(0xFFCBD5E1),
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
                                  onTap: () => setState(
                                    () => _showMassAdjustPanel =
                                        !_showMassAdjustPanel,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text(
                                          'Reajustar',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 3),
                                        Icon(
                                          _showMassAdjustPanel
                                              ? Icons.expand_less_rounded
                                              : Icons.expand_more_rounded,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_showMassAdjustPanel) ...[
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
                                child: Row(
                                  children: [
                                    const Text(
                                      '-10%',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFFCBD5E1),
                                      ),
                                    ),
                                    Expanded(
                                      child: SliderTheme(
                                        data: SliderTheme.of(context).copyWith(
                                          activeTrackColor:
                                              AppColors.brandYellow,
                                          inactiveTrackColor: Colors.white
                                              .withValues(alpha: 0.20),
                                          thumbColor: AppColors.brandYellow,
                                          trackHeight: 4,
                                        ),
                                        child: Slider(
                                          value: _massAdjustPct.clamp(
                                            -10.0,
                                            10.0,
                                          ),
                                          min: -10.0,
                                          max: 10.0,
                                          divisions: 40,
                                          onChanged: _applyMassAdjustment,
                                        ),
                                      ),
                                    ),
                                    const Text(
                                      '+10%',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFFCBD5E1),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (_validationError != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.errorBg,
                            borderRadius: BorderRadius.circular(12),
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
                        const SizedBox(height: 12),
                      ],

                      // Search Bar
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF3FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.brandDarkSurface,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            filled: false,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 11,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            hintText:
                                'Buscar material por nombre o código (ej. CU-01)...',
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
                                      _searchCtrl.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                    icon: const Icon(
                                      Icons.cancel_rounded,
                                      size: 18,
                                      color: AppColors.brandMuted,
                                    ),
                                  )
                                : const Icon(
                                    Icons.filter_list_rounded,
                                    size: 18,
                                    color: AppColors.brandMuted,
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Category Filter Chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildCategoryChip(
                              'all',
                              'Todos',
                              _catalogMaterials.length,
                            ),
                            const SizedBox(width: 8),
                            _buildCategoryChip('cobre', 'Cobres', 1),
                            const SizedBox(width: 8),
                            _buildCategoryChip('aluminio', 'Aluminios', 1),
                            const SizedBox(width: 8),
                            _buildCategoryChip('bronce', 'Bronces', 1),
                            const SizedBox(width: 8),
                            _buildCategoryChip('acero', 'Aceros', 1),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Material Calibration Cards
                      ...visibleMaterials.map(_buildMaterialCalibrationCard),

                      const SizedBox(height: 12),

                      // Floating Summary & Action Dock (#141E38)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.brandDarkSurface,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: const [AppShadows.cardDark],
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.12),
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.brandYellow,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${_catalogMaterials.length} materiales calibrados',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFDAE3F5),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.verified_rounded,
                                        size: 15,
                                        color: Color(0xFF72FE88),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Exacto (none)',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF72FE88),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.brandYellow,
                                  foregroundColor: AppColors.brandDarkSurface,
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: _isSubmitting
                                    ? null
                                    : () => _submit(
                                          PriceListStep2Action.continueToStep3,
                                        ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'Continuar a Revisión Final (Paso 3)',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Icon(Icons.arrow_forward_rounded, size: 19),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 40,
                                    child: TextButton.icon(
                                      style: TextButton.styleFrom(
                                        backgroundColor: Colors.white
                                            .withValues(alpha: 0.10),
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      onPressed: _isSubmitting
                                          ? null
                                          : () => _submit(
                                                PriceListStep2Action
                                                    .backToStep1,
                                              ),
                                      icon: const Icon(
                                        Icons.arrow_back_rounded,
                                        size: 16,
                                      ),
                                      label: const Text(
                                        'Volver a Paso 1',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: SizedBox(
                                    height: 40,
                                    child: TextButton.icon(
                                      style: TextButton.styleFrom(
                                        backgroundColor: Colors.white
                                            .withValues(alpha: 0.10),
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      onPressed: _isSubmitting
                                          ? null
                                          : () => _submit(
                                                PriceListStep2Action.saveDraft,
                                              ),
                                      icon: const Icon(
                                        Icons.bookmark_border_rounded,
                                        size: 16,
                                      ),
                                      label: const Text(
                                        'Guardar Borrador',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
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

  Widget _buildCategoryChip(String id, String label, int count) {
    final selected = _selectedCategory == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandDarkSurface : const Color(0xFFE0E8FB),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.brandDarkSurface,
              ),
            ),
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.20)
                    : const Color(0xFFDAE3F5),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.brandDarkSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialCalibrationCard(_CalibrationMaterialMeta mat) {
    final baseCents = widget.basePricesCents[mat.key] ?? 1000;
    final currCents = _currentPricesCents[mat.key] ?? baseCents;
    final diffCents = currCents - baseCents;
    final diffPct = baseCents > 0 ? (diffCents / baseCents) * 100.0 : 0.0;
    final pctSign = diffPct > 0.05 ? '+' : '';
    final isPositive = diffPct > 0.05;
    final isNegative = diffPct < -0.05;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderWarm, width: 1),
        boxShadow: const [AppShadows.soft],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabecera Material
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: mat.symbolBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    mat.symbol,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: mat.symbolFg,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mat.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandDarkSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${mat.code} • ${mat.category}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF505D84),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isPositive
                      ? const Color(0xFFD1FAE5)
                      : (isNegative
                          ? AppColors.errorBg
                          : const Color(0xFFE2E8F0)),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isPositive
                            ? AppColors.success
                            : (isNegative
                                ? AppColors.error
                                : AppColors.brandMuted),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$pctSign${diffPct.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: isPositive
                            ? const Color(0xFF002107)
                            : (isNegative
                                ? AppColors.error
                                : AppColors.brandMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 2 Columnas: Precio Base (Referencia) + Precio Calibrado Editable (Centavos)
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF3FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Precio Base (Ref.)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              NumberFormatter.formatCurrency(baseCents / 100.0),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF505D84),
                              ),
                            ),
                            const SizedBox(width: 3),
                            const Text(
                              'MXN/kg',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.brandMuted,
                              ),
                            ),
                          ],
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
                    color: AppColors.brandYellowLight.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.brandYellow.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Precio Compra (MXN/kg)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF604100),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Text(
                            '\$',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandDarkSurface,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: TextField(
                              controller: _priceCtrls[mat.key],
                              onChanged: (v) =>
                                  _onSinglePriceChanged(mat.key, v),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d{0,2}'),
                                ),
                              ],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandDarkSurface,
                              ),
                              decoration: const InputDecoration(
                                isDense: true,
                                filled: false,
                                contentPadding: EdgeInsets.zero,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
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
          const SizedBox(height: 8),

          // Campo de Precio de Venta Editable (Entregas a Fundición)
          Builder(
            builder: (_) {
              final buyCents = _currentPricesCents[mat.key] ?? 0;
              final sellCents = _currentSalePricesCents[mat.key] ?? 0;
              final lowMargin =
                  sellCents > 0 && buyCents > 0 && sellCents <= buyCents;
              final marginCents = sellCents - buyCents;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: lowMargin
                        ? const Color(0xFFFCD34D)
                        : const Color(0xFFBBF7D0),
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
                            'Precio Venta (MXN/kg)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF166534),
                            ),
                          ),
                        ),
                        if (sellCents > 0 && buyCents > 0)
                          Text(
                            lowMargin
                                ? 'Venta ≤ Compra'
                                : 'Margen: +${NumberFormatter.formatCurrency(marginCents / 100.0)}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: lowMargin
                                  ? const Color(0xFFD97706)
                                  : const Color(0xFF15803D),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Text(
                          '\$',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF14532D),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: TextField(
                            controller: _salePriceCtrls[mat.key],
                            onChanged: (v) =>
                                _onSingleSalePriceChanged(mat.key, v),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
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
                              hintText: '0.00',
                              hintStyle: TextStyle(
                                color: Color(0xFF86EFAC),
                                fontWeight: FontWeight.w700,
                              ),
                              contentPadding: EdgeInsets.zero,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),

          // KPI Footer Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Variación: ',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.brandMuted,
                    ),
                  ),
                  Text(
                    diffCents == 0
                        ? 'Sin cambio'
                        : '${diffCents > 0 ? '+' : ''}${NumberFormatter.formatCurrency(diffCents / 100.0)}/kg',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: isPositive
                          ? AppColors.success
                          : (isNegative
                              ? AppColors.error
                              : AppColors.brandDarkSurface),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.scale_rounded,
                    size: 14,
                    color: Color(0xFF505D84),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Merma tol: ${mat.defaultShrinkagePct.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.brandMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalibrationMaterialMeta {
  final String key;
  final String symbol;
  final String code;
  final String name;
  final String category;
  final String filterKey;
  final double defaultShrinkagePct;
  final Color symbolBg;
  final Color symbolFg;

  const _CalibrationMaterialMeta({
    required this.key,
    required this.symbol,
    required this.code,
    required this.name,
    required this.category,
    required this.filterKey,
    required this.defaultShrinkagePct,
    required this.symbolBg,
    required this.symbolFg,
  });
}
