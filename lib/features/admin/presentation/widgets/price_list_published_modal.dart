import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';

/// Acción seleccionada por el usuario desde [PriceListPublishedModal].
enum PriceListPublishedAction {
  viewCatalog,
  viewPrices,
  newPurchase,
  backToHome,
}

/// Ventana modal de confirmación tras publicar una lista de precios (Kinetic Amber MVP v1.0).
/// Respeta estrictamente el alcance MVP v1.0:
/// - 100% offline local (sin IPs de básculas ni sincronización Wi-Fi/POS)
/// - Confirma persistencia local, precisión exacta en centavos (`none`),
///   integridad de lista predeterminada única y protección de fotografía histórica.
class PriceListPublishedModal extends StatelessWidget {
  final String folio;
  final String listName;
  final int itemsCount;
  final bool isDefault;
  final DateTime publishedAt;
  final ValueChanged<PriceListPublishedAction> onAction;

  const PriceListPublishedModal({
    super.key,
    required this.folio,
    required this.listName,
    required this.itemsCount,
    required this.isDefault,
    required this.publishedAt,
    required this.onAction,
  });

  static Future<void> show(
    BuildContext context, {
    required String folio,
    required String listName,
    required int itemsCount,
    required bool isDefault,
    required DateTime publishedAt,
    required ValueChanged<PriceListPublishedAction> onAction,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.brandDarkSurface.withValues(alpha: 0.62),
      builder: (_) => PriceListPublishedModal(
        folio: folio,
        listName: listName,
        itemsCount: itemsCount,
        isDefault: isDefault,
        publishedAt: publishedAt,
        onAction: onAction,
      ),
    );
  }

  void _handleAction(BuildContext context, PriceListPublishedAction action) {
    Navigator.of(context).pop();
    onAction(action);
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.90;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surfacePure,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [AppShadows.cardDark],
        ),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Drag Handle & Close Button ────────────────────────────────
              Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFDAE3F5),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () => _handleAction(
                    context,
                    PriceListPublishedAction.viewCatalog,
                  ),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEFF3FF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: AppColors.brandMuted,
                    ),
                  ),
                ),
              ),

              // ── Badge de Éxito Radiante ───────────────────────────────────
              SizedBox(
                width: 96,
                height: 96,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        color: AppColors.brandYellow.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: const Color(0xFF49D867).withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 62,
                      height: 62,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                          colors: [
                            AppColors.success,
                            Color(0xFF49D867),
                          ],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [AppShadows.soft],
                      ),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        size: 34,
                        color: Colors.white,
                      ),
                    ),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: AppColors.brandYellow,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.verified_rounded,
                          size: 13,
                          color: AppColors.brandDarkSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              const Text(
                '¡Lista Publicada con Éxito!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandDarkSurface,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.brandMuted,
                      height: 1.4,
                    ),
                    children: [
                      const TextSpan(text: 'La lista '),
                      TextSpan(
                        text: '"$listName"',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandDarkSurface,
                        ),
                      ),
                      const TextSpan(text: ' ('),
                      TextSpan(
                        text: '#$folio',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandYellowDeep,
                        ),
                      ),
                      TextSpan(
                        text: isDefault
                            ? ') ya está activa por defecto y lista para operar compras inmediatas en caja única.'
                            : ') fue publicada localmente y ya se encuentra vigente en el catálogo.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Tarjeta Navy de Estado de Activación Local (#141E38) ──────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.brandDarkSurface,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [AppShadows.cardDark],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_user_rounded,
                              size: 19,
                              color: AppColors.brandYellow,
                            ),
                            SizedBox(width: 7),
                            Text(
                              'Activación Local MVP',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.30),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF72FE88),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              const Text(
                                '4/4 Verificados',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF72FE88),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    _buildCheckRow(
                      icon: Icons.storage_rounded,
                      title: 'Almacenamiento Local Offline',
                      subtitle: 'Folio #$folio persistido sin red',
                      statusLabel: '100%',
                    ),
                    const SizedBox(height: 8),
                    _buildCheckRow(
                      icon: Icons.payments_rounded,
                      title: 'Tarifas en Centavos Exactos',
                      subtitle: '$itemsCount metales • Redondeo none (2 dec.)',
                      statusLabel: '100%',
                    ),
                    const SizedBox(height: 8),
                    _buildCheckRow(
                      icon: Icons.star_rounded,
                      title: 'Integridad Predeterminada',
                      subtitle: isDefault
                          ? 'Única lista default activa en compras'
                          : 'Disponible como tarifario alterno',
                      statusLabel: '100%',
                    ),
                    const SizedBox(height: 8),
                    _buildCheckRow(
                      icon: Icons.point_of_sale_rounded,
                      title: 'Caja Única • Pago Inmediato',
                      subtitle: 'Fotografía histórica protegida',
                      statusLabel: 'Listo',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ── Resumen de Auditoría Rápida (3 Columnas) ──────────────────
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF3FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            'Emisión',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.brandMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Hoy, ${DateFormatter.formatTime12h(publishedAt)}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brandDarkSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDAE3F5).withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'Metales',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.brandMuted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$itemsCount de $itemsCount',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandYellowDeep,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Column(
                        children: [
                          Text(
                            'Redondeo',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.brandMuted,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Exacto 2d',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ── Acciones Posteriores ──────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandYellow,
                    foregroundColor: AppColors.brandDarkSurface,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => _handleAction(
                    context,
                    PriceListPublishedAction.viewCatalog,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          'Ver Lista Activa en Catálogo',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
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
                      height: 44,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFFE0E8FB),
                          foregroundColor: AppColors.brandDarkSurface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => _handleAction(
                          context,
                          PriceListPublishedAction.viewPrices,
                        ),
                        icon: const Icon(
                          Icons.visibility_rounded,
                          size: 17,
                          color: Color(0xFF505D84),
                        ),
                        label: const Text(
                          'Ver Precios',
                          style: TextStyle(
                            fontSize: 12,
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
                          backgroundColor: const Color(0xFFE0E8FB),
                          foregroundColor: AppColors.brandDarkSurface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => _handleAction(
                          context,
                          PriceListPublishedAction.newPurchase,
                        ),
                        icon: const Icon(
                          Icons.add_shopping_cart_rounded,
                          size: 17,
                          color: AppColors.success,
                        ),
                        label: const Text(
                          'Nueva Compra',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              TextButton(
                onPressed: () => _handleAction(
                  context,
                  PriceListPublishedAction.backToHome,
                ),
                child: const Text(
                  'Aceptar y Volver al Inicio',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF505D84),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required String statusLabel,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    size: 17,
                    color: const Color(0xFFFFDDAE),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                statusLabel,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF72FE88),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.check_circle_rounded,
                size: 17,
                color: Color(0xFF72FE88),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
