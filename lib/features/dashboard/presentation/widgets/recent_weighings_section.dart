import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../purchases/domain/entities/purchase_item.dart';

class RecentWeighingsSection extends StatelessWidget {
  final List<PurchaseItem> purchases;
  final VoidCallback onViewHistory;
  final void Function(PurchaseItem purchase)? onTapItem;

  const RecentWeighingsSection({
    super.key,
    required this.purchases,
    required this.onViewHistory,
    this.onTapItem,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Cabecera: Título y enlace "Ver historial" ────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Últimos Pesajes Registrados',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandDarkSurface,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onViewHistory,
                child: const Text(
                  'Ver historial',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandYellowDeep,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        if (purchases.isEmpty) ...[
          // Si aún no hay tickets en SQLite, mostramos los dos registros de referencia del diseño
          _buildWeighingRow(
            sellerName: 'Don Pepe - Chatarra',
            detailText: 'Cobre 1ra • 24.5 kg • Efectivo',
            amountFormatted: '\$3,675.00',
            timeLabel: '10:14 AM',
            isAmberStyle: true,
          ),
          const SizedBox(height: 8),
          _buildWeighingRow(
            sellerName: 'Taller Mecánico El Sol',
            detailText: 'Aluminio Bote • 62.0 kg • Efectivo',
            amountFormatted: '\$2,170.00',
            timeLabel: '09:48 AM',
            isAmberStyle: false,
          ),
        ] else
          ...purchases.take(5).toList().asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isAmberStyle = index % 2 == 0;
            final paymentMethodLabel = (item.notes?.toUpperCase().contains('SPEI') == true ||
                    item.notes?.toUpperCase().contains('TRANSFER') == true)
                ? 'SPEI'
                : 'Efectivo';
            final totalCents = (item.totalCost * 100).round();

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: onTapItem != null ? () => onTapItem!(item) : null,
                child: _buildWeighingRow(
                  sellerName: item.supplierName?.isNotEmpty == true
                      ? item.supplierName!
                      : 'Vendedor Mostrador #${item.id ?? (index + 1)}',
                  detailText:
                      '${item.materialType.displayName} ${item.quality.displayName} • ${NumberFormatter.formatWeight(item.netQuantity, item.unit.symbol)} • $paymentMethodLabel',
                  amountFormatted: NumberFormatter.formatCurrency(totalCents / 100.0),
                  timeLabel: DateFormatter.formatTime12h(item.purchaseDate),
                  isAmberStyle: isAmberStyle,
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildWeighingRow({
    required String sellerName,
    required String detailText,
    required String amountFormatted,
    required String timeLabel,
    required bool isAmberStyle,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderWarm, width: 1),
        boxShadow: const [AppShadows.soft],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isAmberStyle
                  ? AppColors.brandYellowLight // #FEF1D8
                  : const Color(0xFFEFF6FF),   // bg-blue-50
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Icon(
                Icons.receipt_long_rounded,
                color: isAmberStyle
                    ? AppColors.brandYellowDeep
                    : AppColors.brandDarkSurface,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sellerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandDarkSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detailText,
                  maxLines: 1,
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
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  amountFormatted,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandDarkSurface,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                timeLabel,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  color: AppColors.brandMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
