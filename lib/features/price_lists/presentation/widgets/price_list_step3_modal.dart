import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/number_formatter.dart';

/// Acción seleccionada por el usuario al salir de [PriceListStep3Modal].
enum PriceListStep3Action {
  publishNow,
  backToStep2,
  saveDraft,
}

/// Resultado devuelto por [PriceListStep3Modal].
class PriceListStep3Result {
  final PriceListStep3Action action;
  final bool setAsDefault;
  final Map<String, int> calibratedSalePricesCents;

  const PriceListStep3Result({
    required this.action,
    required this.setAsDefault,
    this.calibratedSalePricesCents = const {},
  });
}

/// Ventana modal Paso 3 de 3 — Revisión Final y Publicación (Kinetic Amber MVP v1.0).
/// Respeta estrictamente el alcance MVP v1.0:
/// - 100% offline local (sin sincronización Wi-Fi a básculas/POS ni push)
/// - Integridad de única lista activa predeterminada (`is_default = 1`)
/// - Precios exactos en centavos (`rounding = none`) y fotografía histórica inmutable
class PriceListStep3Modal extends StatefulWidget {
  final String folio;
  final String listName;
  final String description;
  final bool initialSetAsDefault;
  final Map<String, int> basePricesCents;
  final Map<String, int> calibratedPricesCents;
  final Map<String, int> calibratedSalePricesCents;
  final Future<void> Function(PriceListStep3Result result) onComplete;

  const PriceListStep3Modal({
    super.key,
    required this.folio,
    required this.listName,
    required this.description,
    required this.initialSetAsDefault,
    required this.basePricesCents,
    required this.calibratedPricesCents,
    this.calibratedSalePricesCents = const {},
    required this.onComplete,
  });

  static Future<void> show(
    BuildContext context, {
    required String folio,
    required String listName,
    required String description,
    required bool initialSetAsDefault,
    required Map<String, int> basePricesCents,
    required Map<String, int> calibratedPricesCents,
    Map<String, int> calibratedSalePricesCents = const {},
    required Future<void> Function(PriceListStep3Result result) onComplete,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.brandDarkSurface.withValues(alpha: 0.48),
      builder: (_) => PriceListStep3Modal(
        folio: folio,
        listName: listName,
        description: description,
        initialSetAsDefault: initialSetAsDefault,
        basePricesCents: basePricesCents,
        calibratedPricesCents: calibratedPricesCents,
        calibratedSalePricesCents: calibratedSalePricesCents,
        onComplete: onComplete,
      ),
    );
  }

  @override
  State<PriceListStep3Modal> createState() => _PriceListStep3ModalState();
}

class _PriceListStep3ModalState extends State<PriceListStep3Modal> {
  static const List<_ReviewMaterialMeta> _materials = [
    _ReviewMaterialMeta(
      key: 'cobre',
      badge: 'Cu-1',
      name: 'Cobre 1ra Brillante',
      badgeBg: Color(0xFFFFE7BE),
      badgeFg: Color(0xFF684600),
    ),
    _ReviewMaterialMeta(
      key: 'bronce',
      badge: 'Br-1',
      name: 'Bronce Limpio',
      badgeBg: Color(0xFFFDE6B8),
      badgeFg: Color(0xFF684600),
    ),
    _ReviewMaterialMeta(
      key: 'aluminio',
      badge: 'Al-1',
      name: 'Aluminio Perfil',
      badgeBg: Color(0xFFDAE2FF),
      badgeFg: Color(0xFF38466B),
    ),
    _ReviewMaterialMeta(
      key: 'acero',
      badge: 'Fe-1',
      name: 'Acero Estructural',
      badgeBg: Color(0xFFE2E8F0),
      badgeFg: Color(0xFF141E38),
    ),
  ];

  late bool _setAsDefault;
  late Map<String, TextEditingController> _salePriceCtrls;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _setAsDefault = widget.initialSetAsDefault;
    _salePriceCtrls = {
      for (final m in _materials)
        m.key: TextEditingController(
          text: (widget.calibratedSalePricesCents[m.key] ?? 0) > 0
              ? ((widget.calibratedSalePricesCents[m.key] ?? 0) / 100.0)
                  .toStringAsFixed(2)
              : '',
        ),
    };
  }

  @override
  void dispose() {
    for (final ctrl in _salePriceCtrls.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  double _averageImpactPct() {
    double sum = 0.0;
    int count = 0;
    for (final m in _materials) {
      final base = widget.basePricesCents[m.key] ?? 0;
      final curr = widget.calibratedPricesCents[m.key] ?? base;
      if (base > 0) {
        sum += ((curr - base) / base) * 100.0;
        count++;
      }
    }
    return count > 0 ? sum / count : 0.0;
  }

  int _averageDiffCents() {
    int sum = 0;
    int count = 0;
    for (final m in _materials) {
      final base = widget.basePricesCents[m.key] ?? 0;
      final curr = widget.calibratedPricesCents[m.key] ?? base;
      sum += (curr - base);
      count++;
    }
    return count > 0 ? (sum / count).round() : 0;
  }

  Future<void> _submit(PriceListStep3Action action) async {
    if (_isSubmitting) return;
    final finalSalePrices = <String, int>{};
    for (final m in _materials) {
      final raw = _salePriceCtrls[m.key]!.text.trim().replaceAll(',', '');
      final parsed = raw.isEmpty ? 0.0 : (double.tryParse(raw) ?? 0.0);
      finalSalePrices[m.key] = parsed >= 0 ? (parsed * 100).round() : 0;
    }

    setState(() => _isSubmitting = true);
    try {
      await widget.onComplete(
        PriceListStep3Result(
          action: action,
          setAsDefault: _setAsDefault,
          calibratedSalePricesCents: finalSalePrices,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxHeight = MediaQuery.of(context).size.height * 0.92;

    final avgPct = _averageImpactPct();
    final avgDiffCents = _averageDiffCents();
    final pctSign = avgPct > 0.05 ? '+' : '';
    final diffSign = avgDiffCents > 0 ? '+' : '';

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
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD5C4AF).withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandYellow.withValues(alpha: 0.25),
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
                              const SizedBox(width: 6),
                              Text(
                                '#${widget.folio} • PASO 3 DE 3',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF684600),
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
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
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title & Context Description
                      const Text(
                        'Revisión Final y Publicación',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandDarkSurface,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Verifica los precios calibrados en centavos y confirma la activación local en caja única.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF505D84),
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Stepper de Progreso (100% Completo)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF3FF),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _stepDoneBadge('1. Generales'),
                                Container(
                                  width: 14,
                                  height: 2,
                                  color: const Color(0xFF49D867),
                                ),
                                _stepDoneBadge('2. Calibración'),
                                Container(
                                  width: 14,
                                  height: 2,
                                  color: AppColors.brandYellow,
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 22,
                                      height: 22,
                                      decoration: const BoxDecoration(
                                        color: AppColors.brandYellow,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Center(
                                        child: Text(
                                          '3',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.brandDarkSurface,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Text(
                                      '3. Publicar',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF684600),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                height: 5,
                                width: double.infinity,
                                color: AppColors.brandYellow,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Tarjeta Hero Resumen de Impacto Operativo (Navy #141E38)
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.brandDarkSurface,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: const [AppShadows.cardDark],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            Positioned(
                              right: -36,
                              top: -36,
                              child: Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  color: AppColors.brandYellow
                                      .withValues(alpha: 0.14),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.success
                                                .withValues(alpha: 0.24),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 7,
                                                height: 7,
                                                decoration: const BoxDecoration(
                                                  color: Color(0xFF72FE88),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Flexible(
                                                child: Text(
                                                  _setAsDefault
                                                      ? 'LISTA PARA PUBLICAR • DEFAULT'
                                                      : 'LISTA PARA PUBLICAR • VIGENTE',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: Color(0xFF72FE88),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '#${widget.folio}',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFFCBD5E1),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    widget.listName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_rounded,
                                        size: 14,
                                        color: Color(0xFFFFDDAE),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          widget.description.isNotEmpty
                                              ? widget.description
                                              : 'Operación local en caja única',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: Color(0xFFCBD5E1),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),

                                  // Grid de 3 Métricas de Alto Impacto
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _heroMetricCard(
                                          icon: Icons.category_rounded,
                                          label: 'Catálogo',
                                          value: '${_materials.length}',
                                          valueColor: Colors.white,
                                          subtext: 'Metales',
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _heroMetricCard(
                                          icon: Icons.verified_rounded,
                                          label: 'Redondeo',
                                          value: 'Exacto',
                                          valueColor: const Color(0xFF72FE88),
                                          subtext: '2 dec. (none)',
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _heroMetricCard(
                                          icon: Icons.trending_up_rounded,
                                          label: 'Impacto',
                                          value:
                                              '$pctSign${avgPct.toStringAsFixed(1)}%',
                                          valueColor: const Color(0xFFFFDDAE),
                                          subtext:
                                              '$diffSign${NumberFormatter.formatCurrency(avgDiffCents / 100.0)}/kg',
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),

                                  // Aviso Operativo Local (MVP)
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF101B33),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 28,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: AppColors.brandYellow
                                                .withValues(alpha: 0.20),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: const Icon(
                                            Icons.verified_user_rounded,
                                            size: 16,
                                            color: Color(0xFFFFDDAE),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Expanded(
                                          child: Text(
                                            'Al publicar, la lista queda disponible localmente para compras inmediatas sin alterar tickets históricos ya pagados.',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: Color(0xFFCBD5E1),
                                              height: 1.35,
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
                      const SizedBox(height: 16),

                      // Muestreo de Precios Clave
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_rounded,
                                size: 18,
                                color: AppColors.brandYellowDeep,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Muestreo de Precios Clave',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandDarkSurface,
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: _isSubmitting
                                ? null
                                : () =>
                                    _submit(PriceListStep3Action.backToStep2),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Editar (Paso 2)',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.brandYellowDeep,
                                  ),
                                ),
                                SizedBox(width: 3),
                                Icon(
                                  Icons.edit_rounded,
                                  size: 14,
                                  color: AppColors.brandYellowDeep,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      ..._materials.map((m) {
                        final baseCents = widget.basePricesCents[m.key] ?? 0;
                        final currCents =
                            widget.calibratedPricesCents[m.key] ?? baseCents;
                        final pct = baseCents > 0
                            ? ((currCents - baseCents) / baseCents) * 100.0
                            : 0.0;
                        final sign = pct > 0.05 ? '+' : '';
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: AppColors.surfacePure,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.borderWarm),
                            boxShadow: const [AppShadows.soft],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: m.badgeBg,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Center(
                                        child: Text(
                                          m.badge,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                            color: m.badgeFg,
                                          ),
                                        ),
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
                                              Flexible(
                                                child: Text(
                                                  m.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors
                                                        .brandDarkSurface,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 5),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 1.5,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFD1FAE5),
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                                child: Text(
                                                  '$sign${pct.toStringAsFixed(1)}%',
                                                  style: const TextStyle(
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: Color(0xFF065F46),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Base: ${NumberFormatter.formatCurrency(baseCents / 100.0)}/kg',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppColors.brandMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    'Compra / kg',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.brandMuted,
                                    ),
                                  ),
                                  Text(
                                    NumberFormatter.formatCurrency(
                                      currCents / 100.0,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    width: 96,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF0FDF4),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color(0xFFBBF7D0),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Text(
                                          'V \$',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF166534),
                                          ),
                                        ),
                                        const SizedBox(width: 2),
                                        Expanded(
                                          child: TextField(
                                            controller: _salePriceCtrls[m.key],
                                            textAlign: TextAlign.right,
                                            keyboardType: const TextInputType
                                                .numberWithOptions(
                                              decimal: true,
                                            ),
                                            inputFormatters: [
                                              FilteringTextInputFormatter.allow(
                                                RegExp(r'^\d*\.?\d{0,2}'),
                                              ),
                                            ],
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF14532D),
                                            ),
                                            decoration: const InputDecoration(
                                              isDense: true,
                                              filled: false,
                                              hintText: '0.00',
                                              hintStyle: TextStyle(
                                                color: Color(0xFF86EFAC),
                                                fontSize: 11,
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
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),

                      // Chip de Validación Completa
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF3FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.task_alt_rounded,
                              size: 16,
                              color: AppColors.success,
                            ),
                            SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Precios verificados en centavos exactos (sin redondeo)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF504535),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Opciones de Activación Local
                      const Text(
                        'Opciones de Activación',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandDarkSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfacePure,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderWarm),
                          boxShadow: const [AppShadows.soft],
                        ),
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: () => setState(
                                () => _setAsDefault = !_setAsDefault,
                              ),
                              behavior: HitTestBehavior.opaque,
                              child: Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: AppColors.brandYellow
                                          .withValues(alpha: 0.20),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.star_rounded,
                                      size: 18,
                                      color: AppColors.brandYellowDeep,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Establecer como Predeterminada',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.brandDarkSurface,
                                          ),
                                        ),
                                        Text(
                                          'Reemplaza la tarifa activa propuesta en nuevas compras',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: AppColors.brandMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Checkbox(
                                    value: _setAsDefault,
                                    activeColor: AppColors.brandYellowDeep,
                                    onChanged: (v) => setState(
                                      () => _setAsDefault = v ?? false,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 16, color: AppColors.borderWarm),
                            Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE6EEFF),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.lock_clock_rounded,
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
                                        'Fotografía Histórica Protegida',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.brandDarkSurface,
                                        ),
                                      ),
                                      Text(
                                        'Tickets anteriores conservan el precio exacto de su fecha',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.brandMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 20,
                                  color: AppColors.success,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Panel de Acciones Finales
                      SizedBox(
                        width: double.infinity,
                        height: 52,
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
                              : () =>
                                  _submit(PriceListStep3Action.publishNow),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.rocket_launch_rounded, size: 19),
                              SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Publicar Lista de Precios Ahora',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14.5,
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
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 44,
                              child: TextButton.icon(
                                style: TextButton.styleFrom(
                                  backgroundColor: const Color(0xFFE6EEFF),
                                  foregroundColor: AppColors.brandDarkSurface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: _isSubmitting
                                    ? null
                                    : () => _submit(
                                          PriceListStep3Action.backToStep2,
                                        ),
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  size: 17,
                                ),
                                label: const Text(
                                  'Calibración',
                                  style: TextStyle(
                                    fontSize: 12.5,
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
                              child: TextButton.icon(
                                style: TextButton.styleFrom(
                                  backgroundColor: const Color(0xFFE6EEFF),
                                  foregroundColor: const Color(0xFF505D84),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: _isSubmitting
                                    ? null
                                    : () => _submit(
                                          PriceListStep3Action.saveDraft,
                                        ),
                                icon: const Icon(
                                  Icons.save_rounded,
                                  size: 17,
                                ),
                                label: const Text(
                                  'Borrador',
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

  Widget _stepDoneBadge(String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: Color(0xFF49D867),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            size: 14,
            color: Color(0xFF002107),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: AppColors.brandDarkSurface,
          ),
        ),
      ],
    );
  }

  Widget _heroMetricCard({
    required IconData icon,
    required String label,
    required String value,
    required Color valueColor,
    required String subtext,
  }) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: AppColors.brandDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: const Color(0xFFCBD5E1)),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFCBD5E1),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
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
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFFCBD5E1),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewMaterialMeta {
  final String key;
  final String badge;
  final String name;
  final Color badgeBg;
  final Color badgeFg;

  const _ReviewMaterialMeta({
    required this.key,
    required this.badge,
    required this.name,
    required this.badgeBg,
    required this.badgeFg,
  });
}
