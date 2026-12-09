import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../domain/entities/delivery_cutoff.dart';

/// Ficha detallada del Corte de Entrega a Fundición (`delivery_cutoffs` MVP v1.0).
/// Sigue fielmente el sistema visual Kinetic Amber sin QR y con 0% merma en paquetes limpios.
class DeliveryCutoffCard extends StatelessWidget {
  final DeliveryCutoffRecord cutoff;
  final VoidCallback onViewManifest;
  final VoidCallback onExportManifest;
  final VoidCallback? onConfirmDraft;
  final VoidCallback? onEditCutoff;
  final VoidCallback? onCancelCutoff;

  const DeliveryCutoffCard({
    super.key,
    required this.cutoff,
    required this.onViewManifest,
    required this.onExportManifest,
    this.onConfirmDraft,
    this.onEditCutoff,
    this.onCancelCutoff,
  });

  @override
  Widget build(BuildContext context) {
    final statusStyle = _statusColors(cutoff.status);
    final formattedDate = DateFormatter.formatDate(cutoff.deliveryDate);
    final formattedTime = DateFormatter.formatTime12h(cutoff.deliveryDate);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderWarm, width: 1),
        boxShadow: const [AppShadows.soft],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── 1. Header de Ficha ─────────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandDarkSurface,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            cutoff.shortCode,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusStyle.bg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: statusStyle.border, width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: statusStyle.dot,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${cutoff.status.displayName} • $formattedTime',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: statusStyle.text,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.confirmation_number_outlined,
                          size: 14,
                          color: AppColors.brandMuted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Folio: ${cutoff.folio} • $formattedDate',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.brandMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8ED),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.brandYellow.withValues(alpha: 0.35),
                    width: 1,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.local_shipping_rounded,
                    size: 20,
                    color: AppColors.brandYellowDeep,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── 2. Info Logística Card (Destino libre + Comprador + Notas) ────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderWarm, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.factory_rounded,
                        size: 16,
                        color: AppColors.brandDarkSurface,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'DESTINO DE ENTREGA',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandMuted,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            cutoff.destinationName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandDarkSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: AppColors.borderWarm.withValues(alpha: 0.8),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.badge_rounded,
                              size: 15,
                              color: AppColors.brandYellow,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Comprador',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.brandMuted,
                                    ),
                                  ),
                                  Text(
                                    (cutoff.buyerName != null &&
                                            cutoff.buyerName!.trim().isNotEmpty)
                                        ? cutoff.buyerName!
                                        : 'Destino texto libre',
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
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.sticky_note_2_outlined,
                              size: 15,
                              color: AppColors.brandDarkSurface,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Observaciones',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.brandMuted,
                                    ),
                                  ),
                                  Text(
                                    cutoff.notes.trim().isNotEmpty
                                        ? cutoff.notes.trim()
                                        : 'Despacho directo de patio',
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

          // ── 3. Desglose de Paquetes (0% Merma) ────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Desglose de Paquetes (0% Merma)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandDarkSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8ED),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.brandYellow.withValues(alpha: 0.35),
                    width: 1,
                  ),
                ),
                child: Text(
                  '${cutoff.packages.length} ${cutoff.packages.length == 1 ? 'Lote' : 'Lotes'}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandYellowDeep,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...List.generate(cutoff.packages.length, (index) {
            final pkg = cutoff.packages[index];
            return Padding(
              padding: EdgeInsets.only(
                bottom: index < cutoff.packages.length - 1 ? 8 : 0,
              ),
              child: _buildPackageRow(pkg, index + 1),
            );
          }),
          const SizedBox(height: 12),

          // ── 4. Resumen de Consolidación Limpia (0% Merma — MVP v1.0) ──────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8ED),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.brandYellow.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: AppColors.brandYellowDeep,
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Consolidado Limpio',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandDarkSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfacePure,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppColors.brandYellow.withValues(alpha: 0.45),
                          width: 1,
                        ),
                      ),
                      child: const Text(
                        '0% MERMA • SIN QR',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandYellowDeep,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryMetricBox(
                        label: 'Empaques',
                        value: '${cutoff.totalPackageUnits} uds',
                        isDark: false,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _buildSummaryMetricBox(
                        label: 'Merma',
                        value: '0.0%',
                        isDark: false,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _buildSummaryMetricBox(
                        label: 'Neto Limpio',
                        value:
                            '${NumberFormatter.formatNumber(cutoff.totalNetWeightGrams / 1000.0)} kg',
                        isDark: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  '● 100% Material limpio sin deducción ni merma',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF065F46),
                  ),
                ),
              ],
            ),
          ),

          // ── 5. Acción de Transición de Estado (DRAFT -> CONFIRMED / CANCELLED)
          if (cutoff.status == DeliveryCutoffStatus.draft &&
              onConfirmDraft != null) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandDarkSurface,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onConfirmDraft,
                icon: const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 16,
                  color: AppColors.brandYellow,
                ),
                label: const Text(
                  'Confirmar Corte y Descontar Inventario',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],

          // ── 6. Botones de Acción Directa (Ver Manifiesto / Exportar — SIN QR)
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandYellow,
                    foregroundColor: AppColors.brandDarkSurface,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: onViewManifest,
                  icon: const Icon(Icons.description_rounded, size: 16),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Ver Manifiesto',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfacePure,
                    foregroundColor: AppColors.brandDarkSurface,
                    side: const BorderSide(color: AppColors.borderWarm, width: 1),
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: onExportManifest,
                  icon: const Icon(Icons.print_rounded, size: 16),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Exportar Manifiesto',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          if (cutoff.status != DeliveryCutoffStatus.cancelled &&
              (onEditCutoff != null || onCancelCutoff != null)) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AppColors.borderWarm.withValues(alpha: 0.7),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  if (onEditCutoff != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.scaffoldBackground,
                          foregroundColor: AppColors.brandDarkSurface,
                          side: const BorderSide(
                            color: AppColors.borderWarm,
                            width: 1,
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 9,
                            horizontal: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: onEditCutoff,
                        icon: const Icon(Icons.edit_rounded, size: 16),
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Editar',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (onEditCutoff != null && onCancelCutoff != null)
                    const SizedBox(width: 8),
                  if (onCancelCutoff != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFFFEF2F2),
                          foregroundColor: const Color(0xFFB91C1C),
                          side: const BorderSide(
                            color: Color(0xFFFECACA),
                            width: 1,
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 9,
                            horizontal: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: onCancelCutoff,
                        icon: const Icon(Icons.cancel_outlined, size: 16),
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Cancelar',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPackageRow(DeliveryPackageRecord pkg, int index) {
    final badgeStyle = _metalBadgeColors(pkg.materialSymbol);
    final seq = index.toString().padLeft(2, '0');
    final subtitleParts = <String>[
      '${pkg.packageCount} ${pkg.packageCount == 1 ? pkg.packageType.displayName.toLowerCase() : pkg.packageType.pluralLabel}',
      if (pkg.notes.trim().isNotEmpty) pkg.notes.trim(),
    ];

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderWarm, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: badgeStyle.bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: badgeStyle.border, width: 1),
            ),
            child: Center(
              child: Text(
                pkg.materialSymbol,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: badgeStyle.text,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '#PQ-$seq • ${pkg.materialName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandDarkSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: badgeStyle.tagBg,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        pkg.classificationLabel,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: badgeStyle.tagText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitleParts.join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.brandMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${NumberFormatter.formatNumber(pkg.netWeightKg)} kg',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandDarkSurface,
                ),
              ),
              Text(
                NumberFormatter.formatCurrency(pkg.estimatedValueCents / 100.0),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF047857),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryMetricBox({
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.brandDarkSurface
            : AppColors.surfacePure.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(10),
        border: isDark
            ? null
            : Border.all(
                color: AppColors.brandYellow.withValues(alpha: 0.25),
                width: 1,
              ),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.brandYellow : AppColors.brandMuted,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : AppColors.brandDarkSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  _StatusVisual _statusColors(DeliveryCutoffStatus status) {
    switch (status) {
      case DeliveryCutoffStatus.confirmed:
        return const _StatusVisual(
          bg: Color(0xFFECFDF5),
          border: Color(0xFFA7F3D0),
          dot: Color(0xFF10B981),
          text: Color(0xFF065F46),
        );
      case DeliveryCutoffStatus.draft:
        return const _StatusVisual(
          bg: Color(0xFFFFFBEB),
          border: Color(0xFFFDE68A),
          dot: Color(0xFFD97706),
          text: Color(0xFF92400E),
        );
      case DeliveryCutoffStatus.cancelled:
        return const _StatusVisual(
          bg: Color(0xFFFEF2F2),
          border: Color(0xFFFECACA),
          dot: Color(0xFFBA1A1A),
          text: Color(0xFF991B1B),
        );
    }
  }

  _MetalBadgeVisual _metalBadgeColors(String symbol) {
    switch (symbol.toLowerCase()) {
      case 'cu':
        return _MetalBadgeVisual(
          bg: const Color(0xFFFFF8ED),
          border: AppColors.brandYellow.withValues(alpha: 0.45),
          text: AppColors.brandYellowDeep,
          tagBg: const Color(0xFFD1FAE5),
          tagText: const Color(0xFF065F46),
        );
      case 'al':
        return const _MetalBadgeVisual(
          bg: Color(0xFFF1F5F9),
          border: Color(0xFFCBD5E1),
          text: Color(0xFF334155),
          tagBg: Color(0xFFE0F2FE),
          tagText: Color(0xFF075985),
        );
      case 'bz':
        return const _MetalBadgeVisual(
          bg: Color(0xFFFEF3C7),
          border: Color(0xFFFCD34D),
          text: Color(0xFF78350F),
          tagBg: Color(0xFFFDE68A),
          tagText: Color(0xFF78350F),
        );
      default:
        return const _MetalBadgeVisual(
          bg: Color(0xFFEFF6FF),
          border: Color(0xFFBFDBFE),
          text: Color(0xFF1E40AF),
          tagBg: Color(0xFFDBEAFE),
          tagText: Color(0xFF1E40AF),
        );
    }
  }
}

class _StatusVisual {
  final Color bg;
  final Color border;
  final Color dot;
  final Color text;

  const _StatusVisual({
    required this.bg,
    required this.border,
    required this.dot,
    required this.text,
  });
}

class _MetalBadgeVisual {
  final Color bg;
  final Color border;
  final Color text;
  final Color tagBg;
  final Color tagText;

  const _MetalBadgeVisual({
    required this.bg,
    required this.border,
    required this.text,
    required this.tagBg,
    required this.tagText,
  });
}
