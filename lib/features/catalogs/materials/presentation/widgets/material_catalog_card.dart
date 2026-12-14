import 'package:flutter/material.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/utils/number_formatter.dart';

class MaterialCatalogCard extends StatelessWidget {
  final String code;
  final String name;
  final String description;
  final String materialType; // cobre, bronce, aluminio, acero
  final String classificationCategory; // No Ferroso, Ferroso
  final double pricePerKg;
  final double defaultShrinkagePct;
  final bool isActive;
  final String updatedLabel;
  final VoidCallback onHistoryTap;
  final VoidCallback onEditTap;
  final VoidCallback onDeleteTap;

  const MaterialCatalogCard({
    super.key,
    required this.code,
    required this.name,
    required this.description,
    required this.materialType,
    required this.classificationCategory,
    required this.pricePerKg,
    required this.defaultShrinkagePct,
    required this.isActive,
    required this.updatedLabel,
    required this.onHistoryTap,
    required this.onEditTap,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    final style = _resolveStyle(materialType);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderWarm, width: 1),
        boxShadow: const [AppShadows.soft],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Cabecera: Ícono + Código/Estado + Nombre/Descripción ──────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: style.iconBg,
                  borderRadius: BorderRadius.circular(14),
                  border: style.iconBorder != null
                      ? Border.all(color: style.iconBorder!, width: 1)
                      : null,
                ),
                child: Center(
                  child: Icon(
                    style.icon,
                    color: style.iconColor,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.scaffoldBackground,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.borderWarm, width: 1),
                          ),
                          child: Text(
                            code,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandDarkSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFFD1FAE5)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            isActive ? 'Activo' : 'Inactivo',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isActive
                                  ? const Color(0xFF065F46)
                                  : AppColors.brandMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isActive
                            ? AppColors.brandDarkSurface
                            : AppColors.brandMuted,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: AppColors.brandMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Sub-tarjeta 2 Columnas: Precio Compra y Merma Tolerada ────────
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.borderWarm.withValues(alpha: 0.65),
                width: 1,
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Precio Compra',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandDarkSurface,
                              ),
                              children: [
                                TextSpan(
                                  text: NumberFormatter.formatCurrency(pricePerKg),
                                ),
                                const TextSpan(
                                  text: ' / kg',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.brandMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          updatedLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF059669),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    color: AppColors.borderWarm,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Merma Tolerada',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.brandMuted,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                const Icon(
                                  Icons.tune_rounded,
                                  size: 15,
                                  color: AppColors.brandMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${defaultShrinkagePct.toStringAsFixed(1)}%',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.brandDarkSurface,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          classificationCategory,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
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
          const SizedBox(height: 10),

          // ── Pie de Tarjeta: Historial + Botones Editar / Desactivar ────────
          Container(
            padding: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppColors.borderWarm.withValues(alpha: 0.65),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: InkWell(
                    onTap: onHistoryTap,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.history_rounded,
                            size: 17,
                            color: AppColors.brandMuted,
                          ),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Historial de Precios',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brandMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: onEditTap,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.scaffoldBackground,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.borderWarm, width: 1),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.edit_rounded,
                            size: 17,
                            color: AppColors.brandDarkSurface,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: onDeleteTap,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFFECACA).withValues(alpha: 0.70),
                            width: 1,
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.delete_rounded,
                            size: 17,
                            color: Color(0xFFDC2626),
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
    );
  }

  _MaterialVisualStyle _resolveStyle(String type) {
    switch (type.toLowerCase()) {
      case 'cobre':
        return _MaterialVisualStyle(
          icon: Icons.view_in_ar_rounded,
          iconBg: AppColors.brandYellowLight,
          iconColor: AppColors.brandYellowDeep,
          iconBorder: AppColors.brandYellow.withValues(alpha: 0.30),
        );
      case 'aluminio':
        return const _MaterialVisualStyle(
          icon: Icons.architecture_rounded,
          iconBg: Color(0xFFE8EEF5),
          iconColor: Color(0xFF505D84),
          iconBorder: Color(0xFFCBD5E1),
        );
      case 'bronce':
        return _MaterialVisualStyle(
          icon: Icons.hardware_rounded,
          iconBg: const Color(0xFFFFF4DE),
          iconColor: const Color(0xFFB45309),
          iconBorder: AppColors.brandYellow.withValues(alpha: 0.30),
        );
      case 'acero':
      default:
        return const _MaterialVisualStyle(
          icon: Icons.construction_rounded,
          iconBg: AppColors.brandDarkSurface,
          iconColor: Colors.white,
          iconBorder: null,
        );
    }
  }
}

class _MaterialVisualStyle {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final Color? iconBorder;

  const _MaterialVisualStyle({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.iconBorder,
  });
}
