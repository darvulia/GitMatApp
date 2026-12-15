import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../purchases/data/repositories/purchase_tickets_repository.dart';

class RecentWeighingsSection extends StatelessWidget {
  final List<RecentPurchaseItemRecord> items;
  final VoidCallback onViewHistory;
  final void Function(RecentPurchaseItemRecord record)? onTapItem;

  const RecentWeighingsSection({
    super.key,
    required this.items,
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

        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surfacePure,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderWarm),
            ),
            child: const Text(
              'Aún no hay pesajes registrados.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppColors.brandMuted,
              ),
            ),
          )
        else
          ...items.take(20).toList().asMap().entries.map((entry) {
            final index = entry.key;
            final record = entry.value;
            final item = record.item;
            final ticket = record.ticket;
            final isAmberStyle = index % 2 == 0;

            final materialName = item.materialName.isNotEmpty
                ? item.materialName
                : (item.materialCode ?? 'Material');
            final quantityFormatted = NumberFormatter.formatWeight(
              item.netWeightGrams / 1000.0,
              'kg',
            );
            final pricePerKgFormatted = NumberFormatter.formatCurrency(
              item.pricePerKgCents / 100.0,
            );
            final lineTotalFormatted = NumberFormatter.formatCurrency(
              item.lineTotalCents / 100.0,
            );
            final parsedDate =
                DateTime.tryParse(ticket.purchaseDate) ?? DateTime.now();

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: onTapItem != null ? () => onTapItem!(record) : null,
                child: _buildWeighingRow(
                  materialName: materialName,
                  detailText: '$quantityFormatted • $pricePerKgFormatted / kg',
                  totalFormatted: lineTotalFormatted,
                  timeLabel: DateFormatter.formatTime12h(parsedDate),
                  isAmberStyle: isAmberStyle,
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildWeighingRow({
    required String materialName,
    required String detailText,
    required String totalFormatted,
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
                  : const Color(0xFFEFF6FF), // bg-blue-50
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
                  materialName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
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
                  totalFormatted,
                  style: const TextStyle(
                    fontSize: 12.5,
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
