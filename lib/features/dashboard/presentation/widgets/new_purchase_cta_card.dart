import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class NewPurchaseCtaCard extends StatelessWidget {
  final VoidCallback onTap;

  const NewPurchaseCtaCard({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.brandYellow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.borderNavAmber, // border-amber-300
            width: 1,
          ),
          boxShadow: const [AppShadows.cta],
        ),
        child: Row(
          children: [
            // Icono de báscula w-11 h-11 rounded-2xl bg-[#1D2B4F] text-[#F4B23E]
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.brandDark,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x2B1D2B4F),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.scale_rounded,
                  color: AppColors.brandYellow,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Textos (#141E38)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Nueva Compra de Material',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandDarkSurface,
                      letterSpacing: -0.2,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Registro rápido y pesaje de báscula',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.brandDarkSurface.withValues(alpha: 0.80),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Flecha circular sólida w-8 h-8 rounded-full bg-[#1D2B4F] text-[#F4B23E]
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.brandDark,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.brandYellow,
                  size: 17,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
