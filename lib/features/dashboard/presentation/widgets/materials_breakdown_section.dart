import 'package:flutter/material.dart';
import '../../../../core/constants/material_types.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../purchases/domain/entities/purchase_item.dart';

class MaterialsBreakdownSection extends StatelessWidget {
  final List<PurchaseItem> purchases;
  final Map<MetalType, int> defaultPricesCents;
  final VoidCallback onCatalogTap;

  const MaterialsBreakdownSection({
    super.key,
    required this.purchases,
    required this.defaultPricesCents,
    required this.onCatalogTap,
  });

  @override
  Widget build(BuildContext context) {
    final copperPurchases = purchases.where((p) => p.materialType == MetalType.cobre).toList();
    final bronzePurchases = purchases.where((p) => p.materialType == MetalType.bronce).toList();
    final aluminumPurchases = purchases.where((p) => p.materialType == MetalType.aluminio).toList();
    final steelPurchases = purchases.where((p) => p.materialType == MetalType.acero).toList();

    final hasRealPurchases = purchases.isNotEmpty;

    final int copperGrams = hasRealPurchases
        ? copperPurchases.fold<int>(0, (s, p) => s + (p.netQuantity * 1000).round())
        : 1420000;
    final int copperSpentCents = hasRealPurchases
        ? copperPurchases.fold<int>(0, (s, p) => s + (p.totalCost * 100).round())
        : 20590000;

    final int bronzeGrams = hasRealPurchases
        ? bronzePurchases.fold<int>(0, (s, p) => s + (p.netQuantity * 1000).round())
        : 850000;
    final int bronzeSpentCents = hasRealPurchases
        ? bronzePurchases.fold<int>(0, (s, p) => s + (p.totalCost * 100).round())
        : 8925000;

    final int aluminumGrams = hasRealPurchases
        ? aluminumPurchases.fold<int>(0, (s, p) => s + (p.netQuantity * 1000).round())
        : 1120000;
    final int aluminumSpentCents = hasRealPurchases
        ? aluminumPurchases.fold<int>(0, (s, p) => s + (p.totalCost * 100).round())
        : 3920000;

    final int steelGrams = hasRealPurchases
        ? steelPurchases.fold<int>(0, (s, p) => s + (p.netQuantity * 1000).round())
        : 730000;
    final int steelSpentCents = hasRealPurchases
        ? steelPurchases.fold<int>(0, (s, p) => s + (p.totalCost * 100).round())
        : 511000;

    final totalGrams = copperGrams + bronzeGrams + aluminumGrams + steelGrams;

    final copperPrice = (defaultPricesCents[MetalType.cobre] ?? 14500) / 100.0;
    final bronzePrice = (defaultPricesCents[MetalType.bronce] ?? 10500) / 100.0;
    final aluminumPrice = (defaultPricesCents[MetalType.aluminio] ?? 3500) / 100.0;
    final steelPrice = (defaultPricesCents[MetalType.acero] ?? 700) / 100.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Cabecera de la sección ───────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Desglose de Materiales',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandDarkSurface,
                        letterSpacing: -0.2,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      'Volumen e inversión captada en turno',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: AppColors.brandMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onCatalogTap,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'Catálogo',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandYellowDeep,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.arrow_outward_rounded,
                      size: 15,
                      color: AppColors.brandYellowDeep,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // ── Material 1: Cobre ────────────────────────────────────────────────
        _buildMaterialCard(
          title: 'Cobre (1ra & 2da)',
          badgeText: 'Alta demanda',
          badgeBg: AppColors.brandYellowLight,
          badgeTextColor: AppColors.brandYellowDeep,
          subtitle:
              '${NumberFormatter.formatNumber(copperGrams / 1000.0)} kg captados • ${NumberFormatter.formatCurrency(copperPrice)}/kg',
          amount: _formatCompactOrExact(copperSpentCents),
          subAmount: hasRealPurchases ? '${copperPurchases.length} tickets' : '+8.5% kg',
          subAmountColor: const Color(0xFF059669),
          icon: Icons.cable_rounded,
          iconBg: AppColors.brandYellowLight,
          iconColor: AppColors.brandYellowDeep,
          progressColor: AppColors.brandYellow,
          percentage: hasRealPurchases
              ? (totalGrams > 0 ? copperGrams / totalGrams : 0.0)
              : 0.58,
        ),
        const SizedBox(height: 8),

        // ── Material 2: Bronce ───────────────────────────────────────────────
        _buildMaterialCard(
          title: 'Bronce (Limpio & Mixto)',
          subtitle:
              '${NumberFormatter.formatNumber(bronzeGrams / 1000.0)} kg captados • ${NumberFormatter.formatCurrency(bronzePrice)}/kg',
          amount: _formatCompactOrExact(bronzeSpentCents),
          subAmount: '${hasRealPurchases ? bronzePurchases.length : 4} lotes',
          subAmountColor: AppColors.brandMuted,
          icon: Icons.hardware_rounded,
          iconBg: AppColors.brandYellowLight,
          iconColor: const Color(0xFF78350F), // amber-900
          progressColor: const Color(0xFFB45309), // amber-700
          percentage: hasRealPurchases
              ? (totalGrams > 0 ? bronzeGrams / totalGrams : 0.0)
              : 0.25,
        ),
        const SizedBox(height: 8),

        // ── Material 3: Aluminio ─────────────────────────────────────────────
        _buildMaterialCard(
          title: 'Aluminio (Perfil y Bote)',
          subtitle:
              '${NumberFormatter.formatNumber(aluminumGrams / 1000.0)} kg captados • ${NumberFormatter.formatCurrency(aluminumPrice)}/kg',
          amount: _formatCompactOrExact(aluminumSpentCents),
          subAmount: '${hasRealPurchases ? aluminumPurchases.length : 12} viajes',
          subAmountColor: AppColors.brandMuted,
          icon: Icons.view_in_ar_rounded,
          iconBg: const Color(0xFFF1F5F9), // slate-100
          iconColor: AppColors.brandDarkSurface,
          progressColor: AppColors.brandDarkSurface,
          percentage: hasRealPurchases
              ? (totalGrams > 0 ? aluminumGrams / totalGrams : 0.0)
              : 0.14,
        ),
        const SizedBox(height: 8),

        // ── Material 4: Acero y Chatarra ─────────────────────────────────────
        _buildMaterialCard(
          title: 'Acero / Chatarra Mixta',
          subtitle:
              '${NumberFormatter.formatNumber(steelGrams / 1000.0)} kg captados • ${NumberFormatter.formatCurrency(steelPrice)}/kg',
          amount: _formatCompactOrExact(steelSpentCents),
          subAmount: hasRealPurchases ? '${steelPurchases.length} pesajes' : 'Pesaje camión',
          subAmountColor: AppColors.brandMuted,
          icon: Icons.construction_rounded,
          iconBg: const Color(0xFFF1F5F9), // slate-100
          iconColor: AppColors.brandMuted,
          progressColor: const Color(0xFF94A3B8), // slate-400
          percentage: hasRealPurchases
              ? (totalGrams > 0 ? steelGrams / totalGrams : 0.0)
              : 0.06,
        ),
      ],
    );
  }

  String _formatCompactOrExact(int cents) {
    final value = cents / 100.0;
    if (cents % 100 == 0) {
      return '\$${NumberFormatter.formatNumber(value)}';
    }
    return NumberFormatter.formatCurrency(value);
  }

  Widget _buildMaterialCard({
    required String title,
    String? badgeText,
    Color? badgeBg,
    Color? badgeTextColor,
    required String subtitle,
    required String amount,
    required String subAmount,
    required Color subAmountColor,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required Color progressColor,
    required double percentage,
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
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 20,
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
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandDarkSurface,
                            ),
                          ),
                        ),
                        if (badgeText != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: AppColors.brandYellow.withValues(alpha: 0.30),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              badgeText,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: badgeTextColor,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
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
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      amount,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandDarkSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subAmount,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: subAmountColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Barra de progreso h-1.5 bg-[#EFE9DC]/60
          Container(
            height: 6,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.borderWarm.withValues(alpha: 0.60),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: percentage <= 0 ? 0.0 : percentage.clamp(0.04, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: progressColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
