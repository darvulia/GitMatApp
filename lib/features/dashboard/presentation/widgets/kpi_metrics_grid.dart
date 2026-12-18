import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/number_formatter.dart';

class KpiMetricsGrid extends StatelessWidget {
  final int totalSpentCents;
  final int totalNetGrams;
  final int totalWasteGrams;
  final int totalWeighings;
  final String trendLabel;

  const KpiMetricsGrid({
    super.key,
    required this.totalSpentCents,
    required this.totalNetGrams,
    required this.totalWasteGrams,
    required this.totalWeighings,
    this.trendLabel = '',
  });

  @override
  Widget build(BuildContext context) {
    final totalSpent = totalSpentCents / 100.0;
    final totalNetKg = totalNetGrams / 1000.0;
    final totalWasteKg = totalWasteGrams / 1000.0;
    final grossAfterTareGrams = totalNetGrams + totalWasteGrams;
    final wastePercentage = grossAfterTareGrams > 0
        ? (totalWasteGrams / grossAfterTareGrams) * 100.0
        : 0.0;

    // En el HTML si el monto no tiene centavos fraccionarios en el KPI compacto se muestra limpio o con 2 decimales si existen
    final spentDisplay = (totalSpentCents % 100 == 0)
        ? '\$${NumberFormatter.formatNumber(totalSpent)}'
        : NumberFormatter.formatCurrency(totalSpent);

    return Row(
      children: [
        // ── KPI 1: Comprado ──────────────────────────────────────────────────
        Expanded(
          child: _buildKpiCard(
            label: 'Comprado',
            icon: Icons.payments_outlined,
            iconColor: AppColors.brandYellowDeep,
            iconBg: AppColors.brandYellowLight, // #FEF1D8
            valueWidget: Text(
              spentDisplay,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.brandDarkSurface,
                height: 1.2,
              ),
            ),
            subWidget: _buildTrendSubWidget(),
          ),
        ),
        const SizedBox(width: 10),

        // ── KPI 2: Peso Neto ─────────────────────────────────────────────────
        Expanded(
          child: _buildKpiCard(
            label: 'Peso Neto',
            icon: Icons.scale_outlined,
            iconColor: AppColors.brandDarkSurface,
            iconBg: const Color(0xFFEFF6FF), // bg-blue-50
            valueWidget: RichText(
              maxLines: 1,
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandDarkSurface,
                  height: 1.2,
                ),
                children: [
                  TextSpan(text: '${NumberFormatter.formatNumber(totalNetKg)} '),
                  const TextSpan(
                    text: 'kg',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandMuted,
                    ),
                  ),
                ],
              ),
            ),
            subWidget: Text(
              '$totalWeighings ${totalWeighings == 1 ? 'pesaje' : 'pesajes'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppColors.brandMuted,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),

        // ── KPI 3: Merma ─────────────────────────────────────────────────────
        Expanded(
          child: _buildKpiCard(
            label: 'Merma',
            icon: Icons.scatter_plot_outlined,
            iconColor: const Color(0xFFF43F5E), // text-rose-500
            iconBg: const Color(0xFFFFF1F2),    // bg-rose-50
            valueWidget: Text(
              '${wastePercentage.toStringAsFixed(1)}%',
              maxLines: 1,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.brandDarkSurface,
                height: 1.2,
              ),
            ),
            subWidget: Text(
              '${NumberFormatter.formatNumber(totalWasteKg)} kg',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppColors.brandMuted,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCard({
    required String label,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required Widget valueWidget,
    required Widget subWidget,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderWarm, width: 1),
        boxShadow: const [AppShadows.soft],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandMuted,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: valueWidget,
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: subWidget,
          ),
        ],
      ),
    );
  }

  Widget _buildTrendSubWidget() {
    final trimmed = trendLabel.trim();
    if (trimmed.isEmpty) {
      return const Text(
        'Sin compras',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: AppColors.brandMuted,
        ),
      );
    }

    final isPositiveTrend = trimmed.startsWith('+');
    final isNegativeTrend = trimmed.startsWith('-');
    if (isPositiveTrend || isNegativeTrend) {
      final color =
          isPositiveTrend ? const Color(0xFF059669) : AppColors.warning;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPositiveTrend
                ? Icons.trending_up_rounded
                : Icons.trending_down_rounded,
            color: color,
            size: 12,
          ),
          const SizedBox(width: 2),
          Text(
            trimmed,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      );
    }

    return Text(
      trimmed,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: AppColors.brandMuted,
      ),
    );
  }
}
