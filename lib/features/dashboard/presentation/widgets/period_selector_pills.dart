import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class PeriodSelectorPills extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onPeriodChanged;
  final String monthLabel;
  final String batchLabel;

  const PeriodSelectorPills({
    super.key,
    required this.selectedIndex,
    required this.onPeriodChanged,
    this.monthLabel = 'Mes (Marzo)',
    this.batchLabel = 'Corte #C-085',
  });

  @override
  Widget build(BuildContext context) {
    final options = ['Hoy (Diario)', monthLabel, batchLabel];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderWarm, width: 1),
        boxShadow: const [AppShadows.soft],
      ),
      child: Row(
        children: List.generate(options.length, (index) {
          final isSelected = selectedIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => onPeriodChanged(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.brandYellow : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isSelected
                      ? const [
                          BoxShadow(
                            color: Color(0x1F141E38),
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    options[index],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? AppColors.brandDarkSurface : AppColors.brandMuted,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
