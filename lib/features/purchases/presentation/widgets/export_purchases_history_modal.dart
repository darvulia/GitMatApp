import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/number_formatter.dart';

/// Formato de exportación local 100% offline para el historial de compras.
enum PurchasesExportFormat {
  printablePdfHtml('PDF / Imprimible', 'html'),
  excelCsv('Excel (.csv)', 'csv');

  final String label;
  final String extension;

  const PurchasesExportFormat(this.label, this.extension);
}

/// Acción elegida por el usuario en el modal de exportación.
enum PurchasesExportAction {
  download,
  whatsapp,
  email,
}

/// Configuración devuelta por [ExportPurchasesHistoryModal].
class ExportPurchasesHistoryConfig {
  final PurchasesExportFormat format;
  final bool includeFinancialSummary;
  final bool includeSellerAndRate;
  final PurchasesExportAction action;

  const ExportPurchasesHistoryConfig({
    required this.format,
    required this.includeFinancialSummary,
    required this.includeSellerAndRate,
    required this.action,
  });
}

/// Ventana modal para exportar el historial de compras (`purchase_tickets` MVP v1.0).
/// 100% Offline-First, precisión exacta a 2 decimales (`rounding = none`) y sin QR.
class ExportPurchasesHistoryModal extends StatefulWidget {
  final String periodLabel;
  final String categoryLabel;
  final int recordCount;
  final int totalSpentCents;

  const ExportPurchasesHistoryModal({
    super.key,
    required this.periodLabel,
    required this.categoryLabel,
    required this.recordCount,
    required this.totalSpentCents,
  });

  @override
  State<ExportPurchasesHistoryModal> createState() =>
      _ExportPurchasesHistoryModalState();
}

class _ExportPurchasesHistoryModalState
    extends State<ExportPurchasesHistoryModal> {
  PurchasesExportFormat _selectedFormat =
      PurchasesExportFormat.printablePdfHtml;
  bool _includeFinancialSummary = true;
  bool _includeSellerAndRate = true;

  void _complete(PurchasesExportAction action) {
    Navigator.of(context).pop(
      ExportPurchasesHistoryConfig(
        format: _selectedFormat,
        includeFinancialSummary: _includeFinancialSummary,
        includeSellerAndRate: _includeSellerAndRate,
        action: action,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalFormatted =
        NumberFormatter.formatCurrency(widget.totalSpentCents / 100.0);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: AppColors.borderWarm, width: 1),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Drag Handle ──────────────────────────────────────────────
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderWarm,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // ── Encabezado del Modal ─────────────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Exportar Historial',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandDarkSurface,
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Selecciona el formato y alcance del reporte',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.brandMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEFF3FF),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.close_rounded,
                          size: 19,
                          color: AppColors.brandDarkSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ── Sección 1: Selección de Formato ──────────────────────────
              const Text(
                'FORMATO DE EXPORTACIÓN',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandMuted,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              _buildFormatCard(
                format: PurchasesExportFormat.printablePdfHtml,
                icon: Icons.picture_as_pdf_rounded,
                iconBg: const Color(0xFFFFDAD6),
                iconColor: const Color(0xFFBA1A1A),
                title: 'Documento PDF / Imprimible',
                subtitle:
                    'Ideal para imprimir o compartir en mostrador (incluye resumen KPI)',
              ),
              const SizedBox(height: 10),
              _buildFormatCard(
                format: PurchasesExportFormat.excelCsv,
                icon: Icons.table_view_rounded,
                iconBg: const Color(0xFFECFDF5),
                iconColor: const Color(0xFF006E28),
                title: 'Hoja de Cálculo Excel (.csv)',
                subtitle:
                    'Datos tabulados con peso bruto, neto, merma y tarifas por kg',
              ),
              const SizedBox(height: 16),

              // ── Sección 2: Alcance de los Datos ──────────────────────────
              const Text(
                'ALCANCE DE LOS DATOS',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandMuted,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF3FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.borderWarm.withValues(alpha: 0.8),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.filter_list_rounded,
                      size: 18,
                      color: Color(0xFF505D84),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Período: ${widget.periodLabel} • Categoría: ${widget.categoryLabel} • ${widget.recordCount} ${widget.recordCount == 1 ? 'registro' : 'registros'} ($totalFormatted MXN)',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brandDarkSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),

              // Checkboxes de opciones rápidas
              _buildOptionCheckbox(
                value: _includeFinancialSummary,
                label:
                    'Incluir resumen financiero (Total gastado, Material neto, Merma)',
                onChanged: (v) =>
                    setState(() => _includeFinancialSummary = v ?? true),
              ),
              _buildOptionCheckbox(
                value: _includeSellerAndRate,
                label: 'Incluir detalle de vendedor y tarifa por kg',
                onChanged: (v) =>
                    setState(() => _includeSellerAndRate = v ?? true),
              ),
              const SizedBox(height: 14),

              // ── Botones de Acción ────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandYellow,
                    foregroundColor: AppColors.brandDarkSurface,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => _complete(PurchasesExportAction.download),
                  icon: const Icon(Icons.download_rounded, size: 20),
                  label: const Text(
                    'Descargar Reporte',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.brandDarkSurface,
                          side: const BorderSide(color: AppColors.borderWarm),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () =>
                            _complete(PurchasesExportAction.whatsapp),
                        icon: const Icon(
                          Icons.chat_rounded,
                          size: 17,
                          color: Color(0xFF006E28),
                        ),
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Enviar por WhatsApp',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.brandDarkSurface,
                          side: const BorderSide(color: AppColors.borderWarm),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => _complete(PurchasesExportAction.email),
                        icon: const Icon(
                          Icons.mail_outline_rounded,
                          size: 17,
                          color: Color(0xFF505D84),
                        ),
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Enviar por Correo',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.brandDarkSurface,
                    side: const BorderSide(color: AppColors.borderWarm),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormatCard({
    required PurchasesExportFormat format,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    final selected = _selectedFormat == format;
    return GestureDetector(
      onTap: () => setState(() => _selectedFormat = format),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFFFDDAE).withValues(alpha: 0.32)
              : AppColors.surfacePure,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.brandYellow : AppColors.borderWarm,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Icon(icon, size: 22, color: iconColor)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandDarkSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        selected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 22,
                        color: selected
                            ? const Color(0xFF7F5600)
                            : AppColors.borderWarm,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.brandMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCheckbox({
    required bool value,
    required String label,
    required ValueChanged<bool?> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: value,
                activeColor: AppColors.brandDarkSurface,
                checkColor: AppColors.brandYellow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                onChanged: onChanged,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.brandDarkSurface,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
