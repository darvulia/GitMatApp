import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../domain/entities/delivery_cutoff.dart';

/// Vista previa del Manifiesto de Entrega a Fundición imprimible **sin código QR** (MVP v1.0).
class DeliveryManifestModal extends StatelessWidget {
  final DeliveryCutoffRecord cutoff;
  final VoidCallback onExport;

  const DeliveryManifestModal({
    super.key,
    required this.cutoff,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderWarm,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Encabezado de Manifiesto (Sin QR) ──────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.brandDarkSurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'MANIFIESTO DE ENTREGA',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandYellow,
                            letterSpacing: 0.9,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'SIN QR • 0% MERMA',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      cutoff.folio,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Fecha: ${DateFormatter.formatDate(cutoff.deliveryDate)} • ${DateFormatter.formatTime12h(cutoff.deliveryDate)}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.white.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ── Datos del Destino ──────────────────────────────────────────
              _buildInfoRow('Destino', cutoff.destinationName),
              _buildInfoRow(
                'Comprador',
                (cutoff.buyerName != null && cutoff.buyerName!.trim().isNotEmpty)
                    ? cutoff.buyerName!
                    : 'No especificado (texto libre)',
              ),
              _buildInfoRow('Estado', cutoff.status.displayName),
              if (cutoff.notes.trim().isNotEmpty)
                _buildInfoRow('Observaciones', cutoff.notes.trim()),
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.borderWarm),
              const SizedBox(height: 12),

              // ── Tabla de Paquetes Limpios ──────────────────────────────────
              const Text(
                'DETALLE DE PAQUETES LIMPIOS (0% MERMA)',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandMuted,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              ...List.generate(cutoff.packages.length, (i) {
                final pkg = cutoff.packages[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderWarm),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${i + 1}. ${pkg.materialName} (${pkg.classificationLabel})',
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
                              '${pkg.packageCount} ${pkg.packageType.displayName} • ${NumberFormatter.formatCurrency(pkg.salePricePerKgCents / 100.0)}/kg • Merma: 0%',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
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
                          Text(
                            '${NumberFormatter.formatNumber(pkg.netWeightKg)} kg',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandDarkSurface,
                            ),
                          ),
                          Text(
                            NumberFormatter.formatCurrency(
                              pkg.estimatedValueCents / 100.0,
                            ),
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF047857),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),

              // ── Totales Finales ────────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8ED),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.brandYellow.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  children: [
                    _buildTotalLine(
                      'Total de Empaques',
                      '${cutoff.totalPackageUnits} uds',
                    ),
                    const SizedBox(height: 4),
                    _buildTotalLine(
                      'Peso Neto Limpio Total',
                      '${NumberFormatter.formatNumber(cutoff.totalNetWeightGrams / 1000.0)} kg',
                    ),
                    const SizedBox(height: 4),
                    _buildTotalLine(
                      'Total de Venta (Exacto 2d)',
                      NumberFormatter.formatCurrency(
                        cutoff.totalEstimatedValueCents / 100.0,
                      ),
                      highlight: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Botones del Modal ──────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.brandDarkSurface,
                        side: const BorderSide(color: AppColors.borderWarm),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Cerrar',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandDarkSurface,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        onExport();
                      },
                      icon: const Icon(
                        Icons.print_rounded,
                        size: 18,
                        color: AppColors.brandYellow,
                      ),
                      label: const Text(
                        'Exportar Imprimible',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.brandMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.brandDarkSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalLine(String label, String value, {bool highlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
              color: AppColors.brandDarkSurface,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: highlight ? 14 : 12.5,
            fontWeight: FontWeight.w800,
            color: highlight
                ? const Color(0xFF047857)
                : AppColors.brandDarkSurface,
          ),
        ),
      ],
    );
  }
}
