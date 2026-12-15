import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/material_types.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/utils/uuid_generator.dart';
import '../../../../core/widgets/floating_nav_bar.dart';
import '../../../catalogs/data/repositories/catalogs_repository.dart';
import '../../../price_lists/data/repositories/price_lists_repository.dart';
import '../../data/repositories/purchase_tickets_repository.dart';
import '../../domain/entities/purchase_item.dart';
import '../providers/purchases_provider.dart';
import '../widgets/select_materials_catalog_modal.dart';

/// Estado editable de un renglón dentro del carrito/ticket de compra.
class _CartItemState {
  final CatalogMaterial material;
  final String classificationName;
  final TextEditingController grossController;
  final TextEditingController priceController;
  final TextEditingController shrinkageController;
  bool priceManuallyEdited = false;

  _CartItemState({
    required this.material,
    required this.classificationName,
    required int pricePerKgCents,
    String initialGross = '',
    String initialShrinkage = '0',
  })  : grossController = TextEditingController(text: initialGross),
        priceController = TextEditingController(
          text: (pricePerKgCents / 100.0).toStringAsFixed(2),
        ),
        shrinkageController = TextEditingController(text: initialShrinkage);

  int get pricePerKgCents {
    final parsed =
        double.tryParse(priceController.text.trim().replaceAll(',', '.')) ??
            0.0;
    return parsed > 0 ? (parsed * 100).round() : 0;
  }

  void applyListPriceCents(int cents, {bool force = false}) {
    if (!force && priceManuallyEdited) return;
    priceController.text = (cents / 100.0).toStringAsFixed(2);
    if (force) priceManuallyEdited = false;
  }

  int get grossWeightGrams {
    final parsed =
        double.tryParse(grossController.text.trim().replaceAll(',', '.')) ??
            0.0;
    return parsed > 0 ? (parsed * 1000).round() : 0;
  }

  int get shrinkageWeightGrams {
    final parsed =
        double.tryParse(shrinkageController.text.trim().replaceAll(',', '.')) ??
            0.0;
    return parsed > 0 ? (parsed * 1000).round() : 0;
  }

  int get netWeightGrams =>
      (grossWeightGrams - shrinkageWeightGrams).clamp(0, grossWeightGrams);

  int get lineTotalCents =>
      ((netWeightGrams * pricePerKgCents) / 1000).round();

  void dispose() {
    grossController.dispose();
    priceController.dispose();
    shrinkageController.dispose();
  }
}

/// Pantalla de registro de Compra de Material (Carrito / Ticket Multi-Ítem — MVP v1.1).
/// Diseño Kinetic Amber homólogo al prototipo `01 - Registro de Compra`,
/// precisión entera (gramos/centavos, `rounding = none`) y pago inmediato (`PAID`).
class NewPurchaseScreen extends ConsumerStatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const NewPurchaseScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  ConsumerState<NewPurchaseScreen> createState() => _NewPurchaseScreenState();
}

class _NewPurchaseScreenState extends ConsumerState<NewPurchaseScreen> {
  final List<_CartItemState> _cartItems = [];
  List<CatalogMaterial> _catalogMaterials = const [];
  List<MaterialClassification> _classifications = const [];
  List<PriceListAggregate> _priceLists = const [];
  String? _selectedPriceListId;

  final _totalPaidController = TextEditingController(text: '0.00');
  final _supplierController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  bool _totalPaidManuallyEdited = false;
  bool _isBootstrapping = true;
  bool _isSaving = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final catalogsRepo = ref.read(catalogsRepositoryProvider);
      final priceListsRepo = ref.read(priceListsRepositoryProvider);

      final results = await Future.wait([
        catalogsRepo.getCatalogMaterials(),
        catalogsRepo.getMaterialClassifications(),
        priceListsRepo.getPriceLists(),
      ]);

      final materials = results[0] as List<CatalogMaterial>;
      final classifications = results[1] as List<MaterialClassification>;
      final lists = (results[2] as List<PriceListAggregate>)
          .where((l) => l.list.isActive)
          .toList();

      PriceListAggregate? defaultList;
      for (final l in lists) {
        if (l.list.isDefault) {
          defaultList = l;
          break;
        }
      }
      defaultList ??= lists.isNotEmpty ? lists.first : null;

      if (!mounted) return;
      final stillValidSelection = _selectedPriceListId != null &&
          lists.any((l) => l.list.id == _selectedPriceListId);

      setState(() {
        _catalogMaterials = materials;
        _classifications = classifications;
        _priceLists = lists;
        _selectedPriceListId =
            stillValidSelection ? _selectedPriceListId : defaultList?.list.id;
        final prices = _activePricesMap;
        for (final item in _cartItems) {
          final updatedPrice = prices[item.material.id];
          if (updatedPrice != null && updatedPrice > 0) {
            item.applyListPriceCents(updatedPrice);
          }
        }
        _isBootstrapping = false;
      });
      _syncTotalPaidIfAutomatic();
    } catch (_) {
      if (mounted) {
        setState(() => _isBootstrapping = false);
      }
    }
  }

  @override
  void dispose() {
    for (final item in _cartItems) {
      item.dispose();
    }
    _totalPaidController.dispose();
    _supplierController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  PriceListAggregate? get _activePriceList {
    if (_priceLists.isEmpty) return null;
    for (final l in _priceLists) {
      if (l.list.id == _selectedPriceListId) return l;
    }
    return _priceLists.first;
  }

  Map<String, int> get _activePricesMap =>
      _activePriceList?.pricesPerKgCents ?? const {};

  String _classificationNameFor(String classificationId) {
    for (final c in _classifications) {
      if (c.id == classificationId) return c.name;
    }
    return 'General';
  }

  int get _totalNetWeightGrams =>
      _cartItems.fold<int>(0, (sum, item) => sum + item.netWeightGrams);

  int get _totalPayableCents =>
      _cartItems.fold<int>(0, (sum, item) => sum + item.lineTotalCents);

  int get _totalPaidCents {
    final cleaned =
        _totalPaidController.text.trim().replaceAll(',', '').replaceAll('\$', '');
    final parsed = double.tryParse(cleaned) ?? 0.0;
    return parsed > 0 ? (parsed * 100).round() : 0;
  }

  void _syncTotalPaidIfAutomatic() {
    if (_totalPaidManuallyEdited) return;
    _totalPaidController.text = (_totalPayableCents / 100.0).toStringAsFixed(2);
  }

  void _onPriceListChanged(String? newId) {
    if (newId == null || newId == _selectedPriceListId) return;
    setState(() {
      _selectedPriceListId = newId;
      final prices = _activePricesMap;
      for (final item in _cartItems) {
        final updatedPrice = prices[item.material.id];
        if (updatedPrice != null && updatedPrice > 0) {
          item.applyListPriceCents(updatedPrice, force: true);
        }
      }
      _syncTotalPaidIfAutomatic();
    });
  }

  Future<void> _openCatalogModal() async {
    // Recargar catálogo y listas para reflejar cualquier alta o tarifa reciente
    await _loadInitialData();
    if (!mounted) return;

    final selected = await showModalBottomSheet<List<CatalogMaterial>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SelectMaterialsCatalogModal(
        materials: _catalogMaterials,
        classifications: _classifications,
        pricesPerKgCents: _activePricesMap,
        initiallySelectedIds: _cartItems.map((e) => e.material.id).toSet(),
      ),
    );

    if (selected == null || !mounted) return;

    setState(() {
      final selectedIds = selected.map((m) => m.id).toSet();

      // Remover ítems deseleccionados
      final toRemove =
          _cartItems.where((c) => !selectedIds.contains(c.material.id)).toList();
      for (final rem in toRemove) {
        rem.dispose();
        _cartItems.remove(rem);
      }

      // Agregar nuevos ítems seleccionados sin duplicar los existentes
      final existingIds = _cartItems.map((c) => c.material.id).toSet();
      final prices = _activePricesMap;
      for (final mat in selected) {
        if (!existingIds.contains(mat.id)) {
          _cartItems.add(
            _CartItemState(
              material: mat,
              classificationName: _classificationNameFor(mat.classificationId),
              pricePerKgCents: prices[mat.id] ?? 0,
            ),
          );
        }
      }
      _validationError = null;
      _syncTotalPaidIfAutomatic();
    });
  }

  void _removeCartItem(int index) {
    setState(() {
      final removed = _cartItems.removeAt(index);
      removed.dispose();
      _syncTotalPaidIfAutomatic();
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  MetalType _mapMaterialToLegacyMetal(CatalogMaterial mat) {
    final key = '${mat.id} ${mat.name}'.toLowerCase();
    if (key.contains('cobre') || key.contains('cu')) return MetalType.cobre;
    if (key.contains('bronce') || key.contains('bz')) return MetalType.bronce;
    if (key.contains('aluminio') || key.contains('al')) {
      return MetalType.aluminio;
    }
    return MetalType.acero;
  }

  MaterialQuality _mapQualityToLegacy(String? label) {
    final normalized = (label ?? '').toLowerCase();
    if (normalized.contains('segunda')) return MaterialQuality.segunda;
    if (normalized.contains('tercera')) return MaterialQuality.tercera;
    if (normalized.contains('chatarra') || normalized.contains('estándar')) {
      return MaterialQuality.chatarra;
    }
    return MaterialQuality.primera;
  }

  String _generateFolio(DateTime now) {
    final y = now.year.toString();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    final seq = (now.millisecondsSinceEpoch % 9000 + 1000).toString();
    return 'CMP-$y$m$d-$seq';
  }

  String _formatKg(int grams) {
    final kg = grams / 1000.0;
    if (kg == kg.truncateToDouble()) {
      return kg.toInt().toString();
    }
    return kg
        .toStringAsFixed(2)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  Future<void> _savePurchase() async {
    if (_cartItems.isEmpty) {
      setState(
        () => _validationError =
            'Selecciona al menos un material del catálogo para registrar la compra.',
      );
      return;
    }

    for (final item in _cartItems) {
      if (item.grossWeightGrams <= 0) {
        setState(
          () => _validationError =
              'Captura un Peso Bruto mayor a 0 kg en "${item.material.name}".',
        );
        return;
      }
      if (item.shrinkageWeightGrams > item.grossWeightGrams) {
        setState(
          () => _validationError =
              'La merma en "${item.material.name}" no puede superar el peso bruto.',
        );
        return;
      }
      if (item.netWeightGrams <= 0) {
        setState(
          () => _validationError =
              'El peso neto de "${item.material.name}" debe ser mayor a 0 kg.',
        );
        return;
      }
      if (item.pricePerKgCents <= 0) {
        setState(
          () => _validationError =
              '"${item.material.name}" no tiene tarifa configurada en la lista seleccionada.',
        );
        return;
      }
    }

    if (_totalPaidCents <= 0) {
      setState(
        () => _validationError = 'El Total Pagado debe ser mayor a \$0.00.',
      );
      return;
    }

    setState(() {
      _validationError = null;
      _isSaving = true;
    });

    try {
      final now = DateTime.now();
      final ticketId = UuidGenerator.v4();
      final folio = _generateFolio(now);
      final sellerName = _supplierController.text.trim().isEmpty
          ? null
          : _supplierController.text.trim();
      final notes = _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim();

      final drafts = _cartItems.map((item) {
        return PurchaseTicketItemDraft(
          id: UuidGenerator.v4(),
          materialId: item.material.id,
          materialCode: item.material.code,
          materialName: item.material.name,
          classificationId: item.material.classificationId,
          classificationName: item.classificationName,
          qualityLabel: item.material.qualityLabel,
          grossWeightGrams: item.grossWeightGrams,
          shrinkageType: 'FIXED',
          shrinkageWeightGrams: item.shrinkageWeightGrams,
          netWeightGrams: item.netWeightGrams,
          pricePerKgCents: item.pricePerKgCents,
          lineTotalCents: item.lineTotalCents,
        );
      }).toList();

      // 1. Persistencia transaccional MVP v1.1 (ticket + ítems + caja + inventario)
      final ticketRepo = ref.read(purchaseTicketsRepositoryProvider);
      await ticketRepo.createPurchaseTicketTransaction(
        id: ticketId,
        folio: folio,
        sellerId: null,
        sellerName: sellerName,
        priceListId: _selectedPriceListId,
        purchaseDate: _selectedDate,
        items: drafts,
        totalPaidCentsOverride: _totalPaidCents,
        paymentMethod: 'CASH',
        notes: notes,
      );

      // 2. Espejo hacia tabla legada para mantener sincronizado Dashboard e Historial actual
      final legacyRepo = ref.read(purchasesRepositoryProvider);
      for (final item in _cartItems) {
        final legacyPurchase = PurchaseItem.create(
          materialType: _mapMaterialToLegacyMetal(item.material),
          quality: _mapQualityToLegacy(item.material.qualityLabel),
          unit: UnitType.kilogramos,
          grossQuantity: item.grossWeightGrams / 1000.0,
          wasteQuantity: item.shrinkageWeightGrams / 1000.0,
          unitPrice: item.pricePerKgCents / 100.0,
          supplierName: sellerName,
          notes: notes ?? 'Folio $folio',
          purchaseDate: _selectedDate,
        );
        await legacyRepo.insertPurchase(legacyPurchase);
      }

      ref.invalidate(purchasesListStreamProvider);
      ref.invalidate(purchasesSummaryProvider);
      ref.invalidate(paidPurchaseTicketsStreamProvider);
      ref.invalidate(recentPurchaseItemsStreamProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Compra $folio (${NumberFormatter.formatCurrency(_totalPaidCents / 100.0)}) guardada y pagada',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _validationError = 'Error al guardar la compra: $e');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFFBF9F5),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── TopAppBar (Homologada del HTML) ────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFBF9F5).withValues(alpha: 0.96),
                border: Border(
                  bottom: BorderSide(
                    color: const Color(0xFFEFE9DC).withValues(alpha: 0.8),
                  ),
                ),
              ),
              child: Row(
                children: [
                  _buildCircleTopButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        'Registrar Compra de Material',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF141E38),
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                  ),
                  _buildCircleTopButton(
                    icon: Icons.notifications_none_rounded,
                    showDot: true,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Pago inmediato (PAID) • Precisión exacta a 2 decimales sin redondeo',
                          ),
                          backgroundColor: Color(0xFF141E38),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // ── Main Form Content ──────────────────────────────────────────
            Expanded(
              child: _isBootstrapping
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.brandYellow,
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 130),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. CTA Dashed: Seleccionar materiales del catálogo
                          _buildCatalogSelectorBanner(),
                          const SizedBox(height: 16),

                          // 2. Selector de Lista de Precios
                          _buildPriceListSelector(),
                          const SizedBox(height: 20),

                          // 3. TICKET DE COMPRA (N ÍTEMS) + Agregar más
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'TICKET DE COMPRA (${_cartItems.length} ${_cartItems.length == 1 ? 'ÍTEM' : 'ÍTEMS'})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF6E7787),
                                    letterSpacing: 0.7,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: _openCatalogModal,
                                borderRadius: BorderRadius.circular(8),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 2,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.add_circle_outline_rounded,
                                        size: 16,
                                        color: Color(0xFFD69121),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Agregar más',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFFD69121),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          if (_cartItems.isEmpty)
                            _buildEmptyCartCard()
                          else
                            ..._cartItems.asMap().entries.map(
                                  (entry) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _buildCartItemCard(
                                      entry.key,
                                      entry.value,
                                    ),
                                  ),
                                ),

                          const SizedBox(height: 8),

                          // 4. Fecha de compra
                          _buildDateCard(),
                          const SizedBox(height: 16),

                          // 5. Tarjeta de Resumen de Cálculo
                          _buildSummaryCard(),
                          const SizedBox(height: 16),

                          // 6. Total Pagado ($)
                          _buildTotalPaidCard(),
                          const SizedBox(height: 16),

                          // 7. Campos Opcionales
                          _buildOptionalFieldCard(
                            icon: Icons.person_outline_rounded,
                            controller: _supplierController,
                            hint: 'Proveedor / Vendedor (Opcional)',
                          ),
                          const SizedBox(height: 12),
                          _buildOptionalFieldCard(
                            icon: Icons.notes_rounded,
                            controller: _notesController,
                            hint:
                                'Notas / Observaciones sobre suciedad (Opcional)',
                          ),

                          if (_validationError != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0xFFFECACA),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    size: 18,
                                    color: Color(0xFFBA1A1A),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _validationError!,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFBA1A1A),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 20),

                          // 8. Botón de Acción Principal
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              onPressed: _isSaving ? null : _savePurchase,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFF4B23E),
                                foregroundColor: const Color(0xFF141E38),
                                disabledBackgroundColor:
                                    const Color(0xFFF4B23E).withValues(
                                  alpha: 0.6,
                                ),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: _isSaving
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Color(0xFF141E38),
                                      ),
                                    )
                                  : const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.check_circle_outline_rounded,
                                          size: 20,
                                        ),
                                        SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            'GUARDAR REGISTRO DE COMPRA',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: FloatingAmberBottomNav(
        currentIndex: -1,
        onTabSelected: (index) {
          Navigator.of(context).pop();
          widget.onNavigateTab?.call(index);
        },
        onAddPressed: _openCatalogModal,
      ),
    );
  }

  Widget _buildCircleTopButton({
    required IconData icon,
    required VoidCallback onTap,
    bool showDot = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFEFE9DC)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F141E38),
              blurRadius: 20,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 20, color: const Color(0xFF141E38)),
            if (showDot)
              Positioned(
                top: 9,
                right: 9,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4B23E),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCatalogSelectorBanner() {
    return GestureDetector(
      onTap: _openCatalogModal,
      child: CustomPaint(
        foregroundPainter: _DashedRRectPainter(
          color: const Color(0xFFF4B23E),
          strokeWidth: 2,
          radius: 16,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F141E38),
                blurRadius: 20,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF141E38),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.list_alt_rounded,
                  size: 22,
                  color: Color(0xFFF4B23E),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Seleccionar materiales del catálogo',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF141E38),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Toca para agregar uno o más materiales',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF6E7787),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Color(0xFFF4B23E),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_rounded,
                  size: 20,
                  color: Color(0xFF141E38),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriceListSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEFE9DC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F141E38),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF1D8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.sell_outlined,
              size: 18,
              color: Color(0xFFD69121),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Lista de Precios',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF6E7787),
                  ),
                ),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedPriceListId,
                    isExpanded: true,
                    isDense: true,
                    icon: const Icon(
                      Icons.expand_more_rounded,
                      size: 20,
                      color: Color(0xFF6E7787),
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF141E38),
                    ),
                    items: _priceLists.map((pl) {
                      final label = pl.list.isDefault
                          ? '${pl.list.name} (Por defecto)'
                          : pl.list.name;
                      return DropdownMenuItem<String>(
                        value: pl.list.id,
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: _onPriceListChanged,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCartCard() {
    return GestureDetector(
      onTap: _openCatalogModal,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEFE9DC)),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.shopping_basket_outlined,
              size: 28,
              color: Color(0xFFD69121),
            ),
            SizedBox(height: 8),
            Text(
              'Tu ticket está vacío',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Color(0xFF141E38),
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Toca "Seleccionar materiales del catálogo" para agregar ítems al pesaje.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF6E7787),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItemCard(int index, _CartItemState item) {
    final isPrimaryAccent = index == 0;
    final code = item.material.code ?? item.material.id.toUpperCase();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEFE9DC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D141E38),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header del ítem
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isPrimaryAccent
                      ? const Color(0xFF141E38)
                      : const Color(0xFFFEF1D8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isPrimaryAccent
                      ? Icons.category_rounded
                      : Icons.category_outlined,
                  size: 18,
                  color: isPrimaryAccent
                      ? const Color(0xFFF4B23E)
                      : const Color(0xFFD69121),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.material.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF141E38),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        text: '$code • ',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6E7787),
                        ),
                        children: [
                          TextSpan(
                            text:
                                '${NumberFormatter.formatCurrency(item.pricePerKgCents / 100.0)} / kg',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF141E38),
                            ),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => _removeCartItem(index),
                borderRadius: BorderRadius.circular(8),
                child: const SizedBox(
                  width: 32,
                  height: 32,
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: Color(0xFF6E7787),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Inputs: fila 1 (Peso Bruto + Precio / kg), fila 2 (Merma)
          Row(
            children: [
              Expanded(
                child: _buildItemMetricField(
                  label: 'Peso Bruto (kg)',
                  controller: item.grossController,
                  maxDecimals: 3,
                  hintText: '0',
                  onChanged: (_) => setState(() {
                    _validationError = null;
                    _syncTotalPaidIfAutomatic();
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildItemMetricField(
                  label: 'Precio / kg (\$)',
                  controller: item.priceController,
                  maxDecimals: 2,
                  hintText: '0.00',
                  onChanged: (_) => setState(() {
                    item.priceManuallyEdited = true;
                    _validationError = null;
                    _syncTotalPaidIfAutomatic();
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildItemMetricField(
            label: 'Merma (kg)',
            controller: item.shrinkageController,
            maxDecimals: 3,
            hintText: '0',
            onChanged: (_) => setState(() {
              _validationError = null;
              _syncTotalPaidIfAutomatic();
            }),
          ),
          const SizedBox(height: 10),

          // Footer del ítem: Peso Neto y Subtotal
          Container(
            padding: const EdgeInsets.only(top: 8),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFFEFE9DC)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      text: 'Peso Neto: ',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6E7787),
                      ),
                      children: [
                        TextSpan(
                          text: '${_formatKg(item.netWeightGrams)} kg',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF15803D),
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    NumberFormatter.formatCurrency(item.lineTotalCents / 100.0),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFF4B23E),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemMetricField({
    required String label,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
    int maxDecimals = 3,
    String hintText = '0',
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF9F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEFE9DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFF6E7787),
            ),
          ),
          TextField(
            controller: controller,
            onChanged: onChanged,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                RegExp('^\\d*\\.?\\d{0,$maxDecimals}'),
              ),
            ],
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF141E38),
            ),
            decoration: InputDecoration(
              isDense: true,
              filled: false,
              hintText: hintText,
              hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.only(top: 2, bottom: 2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateCard() {
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEFE9DC)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F141E38),
              blurRadius: 20,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFFBF9F5),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFEFE9DC)),
              ),
              child: const Icon(
                Icons.calendar_today_rounded,
                size: 17,
                color: Color(0xFF141E38),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Fecha de compra',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF6E7787),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormatter.formatDate(_selectedDate),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF141E38),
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

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEFE9DC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D141E38),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Peso Neto Total Aprovechable:',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6E7787),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${_formatKg(_totalNetWeightGrams)} kg',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF15803D),
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFEFE9DC)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'TOTAL A PAGAR:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF141E38),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  NumberFormatter.formatCurrency(_totalPayableCents / 100.0),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFF4B23E),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTotalPaidCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEFE9DC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F141E38),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF1D8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.payments_outlined,
              size: 18,
              color: Color(0xFFD69121),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Pagado (\$)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF6E7787),
                  ),
                ),
                TextField(
                  controller: _totalPaidController,
                  onChanged: (_) {
                    _totalPaidManuallyEdited = true;
                    setState(() => _validationError = null);
                  },
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF141E38),
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    filled: false,
                    hintText: '0.00',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 2),
                  ),
                ),
                const Text(
                  'Puede diferir del total a pagar',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6E7787),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionalFieldCard({
    required IconData icon,
    required TextEditingController controller,
    required String hint,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEFE9DC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F141E38),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF141E38)),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF141E38),
              ),
              decoration: InputDecoration(
                hintText: hint,
                filled: false,
                hintStyle: const TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFF6E7787),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dibuja un borde punteado redondeado (`border-2 border-dashed border-[#F4B23E]`).
class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;

  const _DashedRRectPainter({
    required this.color,
    required this.strokeWidth,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth / 2,
        strokeWidth / 2,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(radius),
    );

    final path = Path()..addRRect(rrect);
    const dashLength = 7.0;
    const gapLength = 5.0;

    for (final ui.PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.radius != radius;
  }
}
