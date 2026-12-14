import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

/// Barra de Navegación Inferior Flotante Oficial de MatApp ("Floating Amber Pill Nav")
/// Diseño: Cápsula flotante redondeada en las 4 esquinas con margen lateral e inferior,
/// 4 pestañas (`Inicio`, `Admin`, `Precios`, `Balance`) con ícono relleno + punto inferior
/// en la pestaña activa, y botón central elevado `+` en marino profundo (`#141E38` / `#1D2B4F`).
class FloatingAmberBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onAddPressed;

  const FloatingAmberBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    required this.onAddPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            // Cápsula flotante redondeada en las 4 esquinas
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              decoration: BoxDecoration(
                color: AppColors.brandYellow, // #F4B23E
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: AppColors.borderNavAmber,
                  width: 1,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x47F4B23E), // Resplandor ámbar cálido alrededor de la cápsula
                    blurRadius: 24,
                    offset: Offset(0, 4),
                    spreadRadius: 1,
                  ),
                  BoxShadow(
                    color: Color(0x14141E38),
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildNavItem(
                    index: 0,
                    activeIcon: Icons.home_rounded,
                    inactiveIcon: Icons.home_outlined,
                    label: 'Inicio',
                  ),
                  _buildNavItem(
                    index: 1,
                    activeIcon: Icons.dashboard_rounded,
                    inactiveIcon: Icons.dashboard_outlined,
                    label: 'Admin',
                  ),
                  // Espacio central reservado para el FAB circular (+)
                  const SizedBox(width: 60),
                  _buildNavItem(
                    index: 2,
                    activeIcon: Icons.sell_rounded,
                    inactiveIcon: Icons.sell_outlined,
                    label: 'Precios',
                  ),
                  _buildNavItem(
                    index: 3,
                    activeIcon: Icons.account_balance_wallet_rounded,
                    inactiveIcon: Icons.account_balance_wallet_outlined,
                    label: 'Balance',
                  ),
                ],
              ),
            ),

            // Botón Central Flotante (+) Azul Marino Profundo que sobresale en el borde superior
            Positioned(
              top: -14,
              child: GestureDetector(
                onTap: onAddPressed,
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppColors.brandDarkSurface, // #141E38 marino profundo
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.brandYellow,
                      width: 2.5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x40141E38),
                        blurRadius: 14,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.add_rounded,
                      color: AppColors.brandYellow,
                      size: 30,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData activeIcon,
    required IconData inactiveIcon,
    required String label,
  }) {
    final isSelected = currentIndex == index;
    final color = isSelected
        ? AppColors.brandDarkSurface
        : AppColors.brandDarkSurface.withValues(alpha: 0.72);

    return Expanded(
      child: InkWell(
        onTap: () => onTabSelected(index),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? activeIcon : inactiveIcon,
                size: 23,
                color: color,
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: color,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              // Punto indicador debajo de la pestaña activa
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 5.5,
                height: 5.5,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.brandDarkSurface : Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
