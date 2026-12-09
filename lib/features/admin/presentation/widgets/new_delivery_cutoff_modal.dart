import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../domain/entities/delivery_cutoff.dart';
import 'delivery_package_form_modal.dart';

/// Opción de material disponible para empacar en cortes de entrega.
class DeliveryMaterialOption {
  final String id;
  final String name;
  final String symbol;
  final String classification;
  final int pricePerKgCents;

  const DeliveryMaterialOption({
    required this.id,
    required this.name,
    required this.symbol,
    required this.classification,
    required this.pricePerKgCents,
  });
}

/// Resultado del modal de creación o edición de un corte de entrega (`delivery_cutoffs` MVP v1.0).
class NewDeliveryCutoffResult {
  final String destinationName;
  final String? buyerName;
  final DateTime deliveryDate;
  final String notes;
  final List<DeliveryPackageRecord> packages;
  final bool confirmImmediately;
  final bool openManifestOnSave;

  const NewDeliveryCutoffResult({
    required this.destinationName,
    this.buyerName,
    required this.deliveryDate,
    required this.notes,
    required this.packages,
    required this.confirmImmediately,
    required this.openManifestOnSave,
  });
}

/// Ventana modal para registrar o editar un corte de entrega a fundición (`delivery_cutoffs` MVP v1.0).
/// Sigue fielmente el sistema visual Kinetic Amber: 0% merma en paquetes limpios, sin QR y sin integración de báscula.
class NewDeliveryCutoffModal extends StatefulWidget {
  final List<DeliveryMaterialOption> materials;
  final List<String> buyerSuggestions;
  final Map<String, int> currentStockByMaterialGrams;
  final String folioPreview;
  final DeliveryCutoffRecord? initialCutoff;

  const NewDeliveryCutoffModal({
    super.key,
    required this.materials,
    required this.buyerSuggestions,
    required this.currentStockByMaterialGrams,
    required this.folioPreview,
    this.initialCutoff,
  });

  @override
  State<NewDeliveryCutoffModal> createState() => _NewDeliveryCutoffModalState();
}

class _NewDeliveryCutoffModalState extends State<NewDeliveryCutoffModal> {
  final _destinationController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedBuyer;
  late DateTime _deliveryDate;

  final List<DeliveryPackageRecord> _packages = [];
  bool _generateManifestOnConfirm = true;
  String? _validationError;

  bool get _isEditing => widget.initialCutoff != null;
  bool get _isEditingConfirmed =>
      widget.initialCutoff?.status == DeliveryCutoffStatus.confirmed;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialCutoff;
    if (initial != null) {
      _destinationController.text = initial.destinationName;
      _notesController.text = initial.notes;
      _selectedBuyer = initial.buyerName;
      _deliveryDate = initial.deliveryDate;
      _packages.addAll(initial.packages);
    } else {
      _deliveryDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _destinationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDeliveryDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _deliveryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deliveryDate),
    );
    if (!mounted) return;

    setState(() {
      _deliveryDate = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime?.hour ?? _deliveryDate.hour,
        pickedTime?.minute ?? _deliveryDate.minute,
      );
    });
  }

  Future<void> _openAddPackageModal() async {
    bool keepAdding = true;
    while (keepAdding && mounted) {
      final result = await showModalBottomSheet<DeliveryPackageModalResult>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => DeliveryPackageFormModal(
          materials: widget.materials,
          packageSequenceNumber: _packages.length + 1,
        ),
      );
      if (result == null || result.package == null || !mounted) {
        keepAdding = false;
        break;
      }
      setState(() {
        _validationError = null;
        _packages.add(result.package!);
      });
      keepAdding = result.addAnother;
    }
  }

  Future<void> _openEditPackageModal(int index) async {
    final existing = _packages[index];
    final result = await showModalBottomSheet<DeliveryPackageModalResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DeliveryPackageFormModal(
        materials: widget.materials,
        packageSequenceNumber: index + 1,
        initialPackage: existing,
      ),
    );
    if (result == null || !mounted) return;
    if (result.deleteRequested) {
      setState(() => _packages.removeAt(index));
      return;
    }
    if (result.package != null) {
      setState(() {
        _validationError = null;
        _packages[index] = result.package!;
      });
    }
  }

  Future<void> _submit({required bool confirmImmediately}) async {
    final destination = _destinationController.text.trim();
    if (destination.isEmpty) {
      setState(
        () => _validationError = 'Captura el destino de entrega (texto libre).',
      );
      return;
    }
    if (_packages.isEmpty) {
      setState(
        () => _validationError = 'Agrega al menos un paquete limpio al corte.',
      );
      return;
    }

    // Regla MVP (`warning`): si al confirmar se deja inventario negativo, advertir y permitir continuar.
    if (confirmImmediately) {
      final shortages = DeliveryCutoffDomain.evaluateInventoryShortages(
        currentStockByMaterialGrams: widget.currentStockByMaterialGrams,
        packages: _packages,
      );
      if (shortages.isNotEmpty) {
        final proceed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.surfacePure,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: const Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFD97706),
                  size: 24,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Inventario insuficiente',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandDarkSurface,
                    ),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Esta entrega dejará saldo negativo en los siguientes materiales. Puedes continuar si deseas registrar la salida:',
                  style: TextStyle(fontSize: 12.5, color: AppColors.brandMuted),
                ),
                const SizedBox(height: 10),
                ...shortages.map(
                  (w) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          w.materialName,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandDarkSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Actual: ${NumberFormatter.formatNumber(w.currentStockGrams / 1000.0)} kg • Solicitado: ${NumberFormatter.formatNumber(w.requestedGrams / 1000.0)} kg',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF92400E),
                          ),
                        ),
                        Text(
                          'Saldo resultante: ${NumberFormatter.formatNumber(w.resultingBalanceGrams / 1000.0)} kg',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text(
                  'Revisar',
                  style: TextStyle(color: AppColors.brandMuted),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandDarkSurface,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text(
                  'Continuar y Confirmar',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        );
        if (proceed != true || !mounted) return;
      }
    }

    Navigator.of(context).pop(
      NewDeliveryCutoffResult(
        destinationName: destination,
        buyerName: _selectedBuyer,
        deliveryDate: _deliveryDate,
        notes: _notesController.text.trim(),
        packages: List<DeliveryPackageRecord>.unmodifiable(_packages),
        confirmImmediately: confirmImmediately,
        openManifestOnSave: confirmImmediately && _generateManifestOnConfirm,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxHeight = MediaQuery.of(context).size.height * 0.92;

    final int totalNetGrams =
        _packages.fold<int>(0, (sum, p) => sum + p.netWeightGrams);
    final int totalUnits =
        _packages.fold<int>(0, (sum, p) => sum + p.packageCount);
    final int totalValueCents =
        _packages.fold<int>(0, (sum, p) => sum + p.estimatedValueCents);
    final shortages = DeliveryCutoffDomain.evaluateInventoryShortages(
      currentStockByMaterialGrams: widget.currentStockByMaterialGrams,
      packages: _packages,
    );

    final folioBadge = _isEditing
        ? widget.initialCutoff!.folio
        : widget.folioPreview;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surfacePure,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(
            top: BorderSide(color: AppColors.borderWarm, width: 1),
          ),
        ),
        padding: EdgeInsets.fromLTRB(18, 12, 18, 18 + bottomInset),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Drag Handle Superior ────────────────────────────────────
                Center(
                  child: Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.borderWarm,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // ── Encabezado del Modal con Close Trigger y Badges ─────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.brandDarkSurface,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  folioBadge,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F8F2),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: const Color(0xFFC2EED9),
                                    width: 1,
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.circle,
                                      size: 7,
                                      color: Color(0xFF10B981),
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      '0% Merma Limpio',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF0A6C45),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isEditing
                                ? 'Editar Corte de Entrega'
                                : 'Nuevo Corte de Entrega',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandDarkSurface,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _isEditing
                                ? 'Modifica destino, observaciones o paquetes limpios del corte seleccionado.'
                                : 'Consolidación de paquetes clasificados para despacho a fundición o cliente final.',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.brandMuted,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.scaffoldBackground,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.borderWarm),
                          boxShadow: const [AppShadows.soft],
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
                const SizedBox(height: 14),

                // ── Tarjeta Resumen Superior (Navy Premium Gradient) ────────
                _buildNavySummaryBanner(
                  packagesCount: _packages.length,
                  totalUnits: totalUnits,
                  totalNetGrams: totalNetGrams,
                  totalValueCents: totalValueCents,
                  hasShortages: shortages.isNotEmpty,
                ),
                const SizedBox(height: 16),

                // ── SECCIÓN 1: Destino y Datos de Entrega ───────────────────
                _buildSectionHeader(
                  icon: Icons.domain_rounded,
                  title: '1. DESTINO Y LOGÍSTICA DE ENTREGA',
                  trailingBadge: 'Texto libre',
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBackground,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.borderWarm),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Destino / Cliente Receptor
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfacePure,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.borderWarm),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF8ED),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.brandYellow
                                      .withValues(alpha: 0.35),
                                ),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.factory_rounded,
                                  size: 19,
                                  color: AppColors.brandYellowDeep,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'DESTINO / CLIENTE RECEPTOR *',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brandMuted,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  TextField(
                                    controller: _destinationController,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                    decoration: const InputDecoration(
                                      isDense: true,
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.only(top: 3),
                                      hintText:
                                          'Ej. Fundidora Metales del Norte S.A.',
                                      hintStyle: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.brandMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (widget.buyerSuggestions.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: widget.buyerSuggestions.map((buyer) {
                              final isSelected = _selectedBuyer == buyer;
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedBuyer =
                                          isSelected ? null : buyer;
                                      if (!isSelected) {
                                        _destinationController.text = buyer;
                                      }
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.brandDarkSurface
                                          : AppColors.surfacePure,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.brandDarkSurface
                                            : AppColors.borderWarm,
                                      ),
                                    ),
                                    child: Text(
                                      buyer,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? Colors.white
                                            : AppColors.brandDarkSurface,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),

                      // Grid 2 columnas: Comprador Opcional + Observaciones
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.surfacePure,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.borderWarm),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.badge_rounded,
                                        size: 14,
                                        color: AppColors.brandYellow,
                                      ),
                                      SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          'COMPRADOR',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.brandMuted,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _selectedBuyer ?? 'Destino libre',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'Opcional (MVP)',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      color: AppColors.brandMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.surfacePure,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.borderWarm),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.local_shipping_rounded,
                                        size: 14,
                                        color: AppColors.brandDarkSurface,
                                      ),
                                      SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          'UNIDAD / NOTAS',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.brandMuted,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  TextField(
                                    controller: _notesController,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                    decoration: const InputDecoration(
                                      isDense: true,
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.only(top: 4),
                                      hintText: 'Ej. Rabón #04...',
                                      hintStyle: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.brandMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Fila Fecha / Hora de Salida
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.schedule_rounded,
                                  size: 16,
                                  color: AppColors.brandDarkSurface,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    'Salida: ${DateFormatter.formatDate(_deliveryDate)} • ${DateFormatter.formatTime12h(_deliveryDate)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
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
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _pickDeliveryDateTime,
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Modificar',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brandYellowDeep,
                                  ),
                                ),
                                SizedBox(width: 3),
                                Icon(
                                  Icons.edit_rounded,
                                  size: 14,
                                  color: AppColors.brandYellowDeep,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ── SECCIÓN 2: Paquetes Clasificados (0% Merma) ─────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Flexible(
                            child: Text(
                              '2. PAQUETES (0% MERMA)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandDarkSurface,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8ED),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.brandYellow
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                            child: Text(
                              '${_packages.length} Lotes',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandYellowDeep,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _openAddPackageModal,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandDarkSurface,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_rounded,
                              size: 14,
                              color: AppColors.brandYellow,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Agregar Lote',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandYellow,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Lista de Paquetes Agregados
                if (_packages.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.scaffoldBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderWarm),
                    ),
                    child: const Text(
                      'Aún no hay paquetes agregados. Usa "+ Agregar Lote" para añadir material limpio (0% merma).',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.brandMuted,
                      ),
                    ),
                  )
                else
                  ...List.generate(_packages.length, (index) {
                    final pkg = _packages[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index < _packages.length - 1 ? 8 : 0,
                      ),
                      child: _buildPackageItemTile(pkg, index),
                    );
                  }),
                const SizedBox(height: 16),

                // ── SECCIÓN 3: Consolidado de Salida y Manifiesto (Sin QR) ──
                _buildSectionHeader(
                  icon: Icons.scale_rounded,
                  title: '3. CONSOLIDADO Y MANIFIESTO',
                  trailingBadge: 'Sin QR • MVP',
                  trailingIsEmerald: true,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildScaleBox(
                        label: 'EMPAQUES',
                        value: '$totalUnits uds',
                        caption: '${_packages.length} lotes',
                        isDark: false,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildScaleBox(
                        label: 'MERMA',
                        value: '0.0%',
                        caption: 'Material limpio',
                        isDark: false,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildScaleBox(
                        label: 'NETO LIMPIO',
                        value:
                            '${NumberFormatter.formatNumber(totalNetGrams / 1000.0)} kg',
                        caption: '100% Cobrable',
                        isDark: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBackground,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.borderWarm),
                  ),
                  child: Column(
                    children: [
                      // Estado de existencia / advertencia no bloqueante
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: shortages.isNotEmpty
                              ? const Color(0xFFFFFBEB)
                              : AppColors.surfacePure,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: shortages.isNotEmpty
                                ? const Color(0xFFFDE68A)
                                : AppColors.borderWarm,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              shortages.isNotEmpty
                                  ? Icons.warning_amber_rounded
                                  : Icons.verified_rounded,
                              size: 18,
                              color: shortages.isNotEmpty
                                  ? const Color(0xFFD97706)
                                  : const Color(0xFF10B981),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    shortages.isNotEmpty
                                        ? 'ADVERTENCIA DE EXISTENCIA NEGATIVA'
                                        : 'VALIDACIÓN DE INVENTARIO',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: shortages.isNotEmpty
                                          ? const Color(0xFF92400E)
                                          : AppColors.brandMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    shortages.isNotEmpty
                                        ? '${shortages.length} ${shortages.length == 1 ? 'material quedará' : 'materiales quedarán'} en saldo negativo (permitido por regla warning).'
                                        : 'Listo para generar salidas DELIVERY_OUT al confirmar.',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Switch Generar Manifiesto Imprimible (Sin QR)
                      Row(
                        children: [
                          const Icon(
                            Icons.description_outlined,
                            size: 20,
                            color: AppColors.brandDarkSurface,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Abrir Manifiesto Imprimible (Sin QR)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brandDarkSurface,
                                  ),
                                ),
                                Text(
                                  'Vista imprimible local lista para entrega a fundición',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.brandMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: _generateManifestOnConfirm,
                            activeTrackColor: AppColors.brandYellow,
                            activeThumbColor: AppColors.brandDarkSurface,
                            onChanged: (v) {
                              setState(() => _generateManifestOnConfirm = v);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                if (_validationError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _validationError!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.error,
                    ),
                  ),
                ],
                const SizedBox(height: 16),

                // ── SECCIÓN 4: Botones de Acción Principales ────────────────
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandYellow,
                      foregroundColor: AppColors.brandDarkSurface,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(
                          color: Color(0xFFFCD34D),
                          width: 1,
                        ),
                      ),
                    ),
                    onPressed: () => _submit(confirmImmediately: true),
                    icon: Icon(
                      _isEditingConfirmed
                          ? Icons.save_rounded
                          : Icons.description_rounded,
                      size: 19,
                    ),
                    label: Text(
                      _isEditingConfirmed
                          ? 'Guardar Cambios del Corte'
                          : 'Confirmar y Generar Manifiesto',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.surfacePure,
                      foregroundColor: AppColors.brandDarkSurface,
                      side: const BorderSide(
                        color: AppColors.borderWarm,
                        width: 1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _isEditingConfirmed
                        ? () => Navigator.of(context).pop()
                        : () => _submit(confirmImmediately: false),
                    icon: Icon(
                      _isEditingConfirmed
                          ? Icons.close_rounded
                          : Icons.save_outlined,
                      size: 17,
                    ),
                    label: Text(
                      _isEditingConfirmed
                          ? 'Cancelar Edición'
                          : 'Guardar como Borrador',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavySummaryBanner({
    required int packagesCount,
    required int totalUnits,
    required int totalNetGrams,
    required int totalValueCents,
    required bool hasShortages,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF141E38),
            Color(0xFF1D2B4F),
            Color(0xFF121B33),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [AppShadows.cardDark],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              right: -28,
              bottom: -28,
              child: Container(
                width: 128,
                height: 128,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.brandYellow.withValues(alpha: 0.16),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: AppColors.brandYellow
                                    .withValues(alpha: 0.20),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.local_shipping_rounded,
                                  size: 16,
                                  color: AppColors.brandYellow,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Flexible(
                              child: Text(
                                'RESUMEN DE DESPACHO',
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF064E3B).withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color:
                                const Color(0xFF10B981).withValues(alpha: 0.30),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 7,
                              color: Color(0xFF34D399),
                            ),
                            SizedBox(width: 5),
                            Text(
                              '0% Merma',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF34D399),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lotes',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.72),
                              ),
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '$packagesCount Paq.',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Text(
                              '$totalUnits empaques',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9.5,
                                color: Colors.white.withValues(alpha: 0.58),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Peso Neto',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.72),
                              ),
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${NumberFormatter.formatNumber(totalNetGrams / 1000.0)} kg',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandYellow,
                                ),
                              ),
                            ),
                            const Text(
                              '100% limpio',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF34D399),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Valor Ref.',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.72),
                              ),
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                NumberFormatter.formatCurrency(
                                  totalValueCents / 100.0,
                                ),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const Text(
                              'MXN exacto 2d',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brandYellow,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Divider(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              hasShortages
                                  ? Icons.warning_amber_rounded
                                  : Icons.inventory_2_outlined,
                              size: 14,
                              color: AppColors.brandYellow,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                hasShortages
                                    ? 'Aviso: genera saldo negativo en inventario'
                                    : 'Empaques: Costal, Paca, Tambor, Cubo',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Sin QR',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF34D399),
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

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required String trailingBadge,
    bool trailingIsEmerald = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Icon(icon, size: 16, color: AppColors.brandYellow),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandDarkSurface,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: trailingIsEmerald
                ? const Color(0xFFECFDF5)
                : AppColors.scaffoldBackground,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: trailingIsEmerald
                  ? const Color(0xFFD1FAE5)
                  : AppColors.borderWarm,
            ),
          ),
          child: Text(
            trailingBadge,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: trailingIsEmerald
                  ? const Color(0xFF047857)
                  : AppColors.brandMuted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPackageItemTile(DeliveryPackageRecord pkg, int index) {
    final seq = (index + 1).toString().padLeft(2, '0');
    final isCu = pkg.materialSymbol.toLowerCase() == 'cu';
    final isAl = pkg.materialSymbol.toLowerCase() == 'al';
    final isBz = pkg.materialSymbol.toLowerCase() == 'bz';

    final Color bg = isCu
        ? const Color(0xFFFFF8ED)
        : isAl
            ? const Color(0xFFF1F5F9)
            : isBz
                ? const Color(0xFFFEF3C7)
                : const Color(0xFFEFF6FF);
    final Color text = isCu
        ? AppColors.brandYellowDeep
        : isAl
            ? const Color(0xFF334155)
            : isBz
                ? const Color(0xFF78350F)
                : const Color(0xFF1E40AF);

    return GestureDetector(
      onTap: () => _openEditPackageModal(index),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.scaffoldBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderWarm),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: text.withValues(alpha: 0.25)),
              ),
              child: Center(
                child: Text(
                  pkg.materialSymbol,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: text,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '#PQ-$seq • ${pkg.materialName}',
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
                    '${pkg.packageCount} ${pkg.packageType.displayName}${pkg.notes.isNotEmpty ? ' • ${pkg.notes}' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.brandMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${NumberFormatter.formatNumber(pkg.netWeightKg)} kg',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandDarkSurface,
                  ),
                ),
                Text(
                  NumberFormatter.formatCurrency(pkg.estimatedValueCents / 100.0),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF047857),
                  ),
                ),
              ],
            ),
            IconButton(
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.only(left: 6),
              tooltip: 'Editar paquete',
              icon: const Icon(
                Icons.edit_outlined,
                size: 17,
                color: AppColors.brandYellowDeep,
              ),
              onPressed: () => _openEditPackageModal(index),
            ),
            IconButton(
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.only(left: 4),
              tooltip: 'Quitar paquete',
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: AppColors.brandMuted,
              ),
              onPressed: () {
                setState(() => _packages.removeAt(index));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScaleBox({
    required String label,
    required String value,
    required String caption,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.brandDarkSurface : AppColors.scaffoldBackground,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? null : Border.all(color: AppColors.borderWarm),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.brandYellow : AppColors.brandMuted,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : AppColors.brandDarkSurface,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9,
              fontWeight: isDark ? FontWeight.w700 : FontWeight.w500,
              color: isDark ? const Color(0xFF34D399) : AppColors.brandMuted,
            ),
          ),
        ],
      ),
    );
  }
}
