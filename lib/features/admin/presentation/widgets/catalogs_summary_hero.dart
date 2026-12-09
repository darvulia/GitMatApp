import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class CatalogsSummaryHero extends StatelessWidget {
  final int materialsCount;
  final int sellersCount;
  final int buyersCount;
  final String lastUpdatedTime;

  const CatalogsSummaryHero({
    super.key,
    required this.materialsCount,
    required this.sellersCount,
    required this.buyersCount,
    required this.lastUpdatedTime,
  });

  @override
  Widget build(BuildContext context) {
    final totalEntities = materialsCount + sellersCount + buyersCount;
    final safeTotal = totalEntities > 0 ? totalEntities : 1;

    final int matFlex = ((materialsCount / safeTotal) * 100).round().clamp(6, 80);
    final int selFlex = ((sellersCount / safeTotal) * 100).round().clamp(10, 80);
    final int buyFlex = ((buyersCount / safeTotal) * 100).round().clamp(6, 80);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.brandDark, // #1D2B4F
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.brandDarkSurface, width: 1),
        boxShadow: const [AppShadows.cardDark],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Resplandor ámbar inferior derecho (-right-6 -bottom-6 w-36 h-36 bg-[#F4B23E]/10)
            Positioned(
              right: -24,
              bottom: -24,
              child: Container(
                width: 144,
                height: 144,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.brandYellow.withValues(alpha: 0.10),
                ),
              ),
            ),
            // Resplandor superior derecho sutil (top-0 right-0 w-24 h-24 bg-white/5)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Fila superior: Entidades Globales + Badge Operación ────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                color: AppColors.brandYellow,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Flexible(
                              child: Text(
                                'ENTIDADES GLOBALES',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandYellow,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.wb_sunny_rounded,
                              size: 13,
                              color: AppColors.brandYellow,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Operación Local',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.90),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // ── Cifra Principal + Chip "activos" + Hora Actualizado ────
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                '$totalEntities',
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.0,
                                  letterSpacing: -0.6,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: const Color(0xFF34D399).withValues(alpha: 0.22),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(
                                      Icons.check_circle_outline_rounded,
                                      size: 13,
                                      color: Color(0xFF34D399),
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'activos',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF34D399),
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Actualizado',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.60),
                            ),
                          ),
                          Text(
                            lastUpdatedTime,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // ── Barra de distribución visual de entidades (3 segmentos) ─
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      height: 8,
                      color: Colors.white.withValues(alpha: 0.10),
                      child: Row(
                        children: [
                          Expanded(
                            flex: matFlex,
                            child: Container(color: AppColors.brandYellow),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            flex: selFlex,
                            child: Container(color: const Color(0xFF34D399)), // emerald-400
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            flex: buyFlex,
                            child: Container(color: const Color(0xFF38BDF8)), // sky-400
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── 3 Pills de Desglose (Materiales, Vendedores, Compradores)
                  Row(
                    children: [
                      Expanded(
                        child: _buildBreakdownPill(
                          label: 'Materiales',
                          count: '$materialsCount',
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildBreakdownPill(
                          label: 'Vendedores',
                          count: '$sellersCount',
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildBreakdownPill(
                          label: 'Compradores',
                          count: '$buyersCount',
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
    );
  }

  Widget _buildBreakdownPill({
    required String label,
    required String count,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppColors.brandYellowLight.withValues(alpha: 0.85),
              ),
            ),
          ),
          const SizedBox(height: 1),
          Text(
            count,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
