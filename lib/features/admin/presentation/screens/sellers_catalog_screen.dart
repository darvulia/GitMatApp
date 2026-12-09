import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/floating_nav_bar.dart';
import '../../../dashboard/presentation/widgets/operator_header.dart';
import '../../../purchases/domain/entities/purchase_item.dart';
import '../../../purchases/presentation/providers/purchases_provider.dart';
import '../../../purchases/presentation/screens/new_purchase_screen.dart';
import '../widgets/seller_catalog_card.dart';
import '../widgets/seller_form_modal.dart';

/// Modelo local del catálogo de vendedores (`sellers` MVP v1.0).
/// Retrocompatible con las llaves almacenadas por `CatalogsScreen`.
class _SellerRecord {
  final String id;
  final String code;
  final String name;
  final String phone;
  final String notes;
  final String sellerType; // 'recolector' | 'empresa'
  final String zone;
  final String primaryMaterial;
  final String tariffLabel;
  final String preferredPayment; // 'CASH' | 'SPEI_TRANSFER' (pago inmediato MVP)
  final bool isFrequent;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const _SellerRecord({
    required this.id,
    required this.code,
    required this.name,
    this.phone = '',
    this.notes = '',
    this.sellerType = 'recolector',
    this.zone = 'Zona Patio',
    this.primaryMaterial = 'Cobre / Bronce',
    this.tariffLabel = 'Lista General',
    this.preferredPayment = 'CASH',
    this.isFrequent = false,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  _SellerRecord copyWith({
    String? code,
    String? name,
    String? phone,
    String? notes,
    String? sellerType,
    String? zone,
    String? primaryMaterial,
    String? tariffLabel,
    String? preferredPayment,
    bool? isFrequent,
    bool? isActive,
    DateTime? updatedAt,
  }) {
    return _SellerRecord(
      id: id,
      code: code ?? this.code,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
      sellerType: sellerType ?? this.sellerType,
      zone: zone ?? this.zone,
      primaryMaterial: primaryMaterial ?? this.primaryMaterial,
      tariffLabel: tariffLabel ?? this.tariffLabel,
      preferredPayment: preferredPayment ?? this.preferredPayment,
      isFrequent: isFrequent ?? this.isFrequent,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'phone': phone,
        'notes': notes,
        'sellerType': sellerType,
        'zone': zone,
        'primaryMaterial': primaryMaterial,
        'tariffLabel': tariffLabel,
        'preferredPayment': preferredPayment,
        'isFrequent': isFrequent,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory _SellerRecord.fromJson(Map<String, dynamic> json, int indexFallback) {
    final name = (json['name'] as String? ?? '').trim();
    final notes = (json['notes'] as String? ?? '').trim();
    final lowerAll = '${name.toLowerCase()} ${notes.toLowerCase()}';

    final inferredType = json['sellerType'] as String? ??
        (lowerAll.contains('taller') ||
                lowerAll.contains('recicl') ||
                lowerAll.contains('empresa') ||
                lowerAll.contains('industrial')
            ? 'empresa'
            : 'recolector');

    final inferredMaterial = json['primaryMaterial'] as String? ??
        (lowerAll.contains('aluminio')
            ? 'Aluminio / Perfil'
            : lowerAll.contains('acero') || lowerAll.contains('chatarra')
                ? 'Acero / Chatarra Mixta'
                : 'Cobre / Bronce');

    final rawPayment = json['preferredPayment'] as String? ?? 'CASH';
    // Regla MVP `immediate`: solo CASH o SPEI_TRANSFER (prohibido crédito)
    final safePayment =
        rawPayment == 'SPEI_TRANSFER' ? 'SPEI_TRANSFER' : 'CASH';

    final now = DateTime.now();
    return _SellerRecord(
      id: json['id'] as String? ?? 'sel-${indexFallback + 1}',
      code: json['code'] as String? ??
          'VEND-${(indexFallback + 1).toString().padLeft(3, '0')}',
      name: name,
      phone: json['phone'] as String? ?? '',
      notes: notes,
      sellerType: inferredType,
      zone: json['zone'] as String? ??
          (inferredType == 'empresa' ? 'Parque Industrial' : 'Zona Norte'),
      primaryMaterial: inferredMaterial,
      tariffLabel: json['tariffLabel'] as String? ??
          (inferredType == 'empresa'
              ? 'Lista Mayoristas'
              : 'Lista General (Día)'),
      preferredPayment: safePayment,
      isFrequent: json['isFrequent'] as bool? ?? (indexFallback < 2),
      isActive: json['isActive'] as bool? ?? true,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ?? now,
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? now,
    );
  }
}

class SellersCatalogScreen extends ConsumerStatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const SellersCatalogScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  ConsumerState<SellersCatalogScreen> createState() => _SellersCatalogScreenState();
}

class _SellersCatalogScreenState extends ConsumerState<SellersCatalogScreen> {
  static const String _sellersStorageKey = 'mvp_catalog_sellers_v1';
  static const String _lastCatalogChangeKey = 'mvp_catalog_last_change_v1';

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'todos'; // todos, recolectores, empresas, frecuentes
  List<_SellerRecord> _sellers = const [];

  String? _toastMessage;
  bool _toastIsError = false;
  Timer? _toastTimer;

  @override
  void initState() {
    super.initState();
    _loadSellers();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSellers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sellersStorageKey);

    List<_SellerRecord> parsed;
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      parsed = [
        for (int i = 0; i < decoded.length; i++)
          _SellerRecord.fromJson(decoded[i] as Map<String, dynamic>, i),
      ];
    } else {
      final now = DateTime.now();
      parsed = [
        _SellerRecord(
          id: 'sel-1',
          code: 'VEND-014',
          name: 'Don Pepe - Chatarra',
          phone: '81 1234 5678',
          notes: 'Recolector frecuente de cobre y bronce',
          sellerType: 'recolector',
          zone: 'Zona Norte',
          primaryMaterial: 'Cobre / Bronce',
          tariffLabel: 'Preferencial (+2%)',
          preferredPayment: 'CASH',
          isFrequent: true,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ),
        _SellerRecord(
          id: 'sel-2',
          code: 'VEND-008',
          name: 'Taller Mecánico El Sol',
          phone: '81 8765 4321',
          notes: 'Aluminio perfil, bote y radiadores',
          sellerType: 'empresa',
          zone: 'Parque Industrial',
          primaryMaterial: 'Aluminio / Perfil',
          tariffLabel: 'Tarifa Estándar (Día)',
          preferredPayment: 'SPEI_TRANSFER',
          isFrequent: true,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ),
        _SellerRecord(
          id: 'sel-3',
          code: 'VEND-021',
          name: 'Reciclados San Nicolás',
          phone: '81 2233 4455',
          notes: 'Acero estructural y chatarra mixta',
          sellerType: 'empresa',
          zone: 'Zona Centro',
          primaryMaterial: 'Acero / Chatarra Mixta',
          tariffLabel: 'Base Catálogo',
          preferredPayment: 'CASH',
          isFrequent: false,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ),
      ];
      await prefs.setString(
        _sellersStorageKey,
        jsonEncode(parsed.map((e) => e.toJson()).toList()),
      );
    }

    if (!mounted) return;
    setState(() => _sellers = parsed);
  }

  Future<void> _persistSellers(
    List<_SellerRecord> updated, {
    String? changeSummary,
  }) async {
    setState(() => _sellers = updated);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _sellersStorageKey,
      jsonEncode(updated.map((e) => e.toJson()).toList()),
    );
    if (changeSummary != null && changeSummary.isNotEmpty) {
      await prefs.setString(_lastCatalogChangeKey, changeSummary);
    }
  }

  void _showToast(String message, {bool isError = false}) {
    _toastTimer?.cancel();
    setState(() {
      _toastMessage = message;
      _toastIsError = isError;
    });
    _toastTimer = Timer(const Duration(milliseconds: 2400), () {
      if (mounted) {
        setState(() => _toastMessage = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final purchasesAsync = ref.watch(purchasesListStreamProvider);
    final purchases = purchasesAsync.valueOrNull ?? const <PurchaseItem>[];

    final activeSellers = _sellers.where((s) => s.isActive).toList();
    final int totalActive = activeSellers.length;
    final int frequentCount = activeSellers.where((s) => s.isFrequent).length;

    final now = DateTime.now();
    final int addedThisMonth = activeSellers
        .where((s) =>
            s.createdAt.year == now.year && s.createdAt.month == now.month)
        .length;

    // Volumen comprado en el mes actual (kg netos)
    final double monthlyNetKg = purchases
        .where((p) =>
            p.purchaseDate.year == now.year &&
            p.purchaseDate.month == now.month)
        .fold<double>(0.0, (sum, p) => sum + p.netQuantity);

    final String monthlyVolumeText = monthlyNetKg >= 1000
        ? '${(monthlyNetKg / 1000).toStringAsFixed(1)} t'
        : '${monthlyNetKg.toStringAsFixed(0)} kg';

    // Filtrado por categoría y búsqueda
    final query = _searchQuery.toLowerCase().trim();
    final filteredSellers = activeSellers.where((seller) {
      if (_selectedFilter == 'recolectores' &&
          seller.sellerType != 'recolector') {
        return false;
      }
      if (_selectedFilter == 'empresas' && seller.sellerType != 'empresa') {
        return false;
      }
      if (_selectedFilter == 'frecuentes' && !seller.isFrequent) {
        return false;
      }

      if (query.isEmpty) return true;
      return seller.name.toLowerCase().contains(query) ||
          seller.code.toLowerCase().contains(query) ||
          seller.phone.toLowerCase().contains(query) ||
          seller.zone.toLowerCase().contains(query) ||
          seller.primaryMaterial.toLowerCase().contains(query) ||
          seller.notes.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.scaffoldBackground, // #FBF9F5
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                // ── TopBar Fija Homologada ───────────────────────────────────
                OperatorHeader(
                  operatorName: 'Alex Harrison',
                  operatorRole: 'Comprador • Caja Principal',
                  onNotificationTap: () => _showToast(
                    '$totalActive vendedores activos en catálogo local',
                  ),
                ),

                // ── Contenido Desplazable ────────────────────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 126),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Navegación contextual (← Catálogos | N Vendedores Activos)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.of(context).pop(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfacePure,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppColors.borderWarm,
                                    width: 1,
                                  ),
                                  boxShadow: const [AppShadows.soft],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(
                                      Icons.arrow_back_rounded,
                                      size: 16,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'Catálogos',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.brandDarkSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: const Color(0xFFA7F3D0),
                                  width: 1,
                                ),
                                boxShadow: const [AppShadows.soft],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF10B981),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '$totalActive Vendedores Activos',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF065F46),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // 2. Encabezado + Botón "+ Nuevo"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Catálogo de Vendedores',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brandDarkSurface,
                                      letterSpacing: -0.4,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Proveedores, recolectores y tarifas pactadas',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.brandMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: () => _openSellerFormModal(context),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.brandYellow,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: const [AppShadows.soft],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(
                                      Icons.add_rounded,
                                      size: 18,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Nuevo',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.brandDarkSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // 3. Tarjetas de Métricas Rápidas (3 Columnas)
                        Row(
                          children: [
                            Expanded(
                              child: _buildMetricCard(
                                label: 'Total Activos',
                                value: '$totalActive',
                                badgeWidget: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD1FAE5),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '+$addedThisMonth este mes',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF065F46),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildMetricCard(
                                label: 'Frecuentes',
                                value: '$frequentCount',
                                badgeWidget: const Text(
                                  'Entrega semanal',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.brandMuted,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildMetricCard(
                                label: 'Volumen Mes',
                                value: monthlyVolumeText,
                                badgeWidget: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF3C7),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Text(
                                    'Metales / Cu',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF78350F),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // 4. Buscador Estilizado
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfacePure,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.borderWarm,
                              width: 1,
                            ),
                            boxShadow: const [AppShadows.soft],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => setState(() => _searchQuery = v),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.brandDarkSurface,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              filled: false,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              hintText: 'Buscar por nombre, teléfono o zona...',
                              hintStyle: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.brandMuted,
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                size: 20,
                                color: AppColors.brandMuted,
                              ),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                      icon: const Icon(
                                        Icons.cancel_rounded,
                                        size: 18,
                                        color: AppColors.brandMuted,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // 5. Filter Chips Scrollable
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterChip(
                                id: 'todos',
                                label: 'Todos ($totalActive)',
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                id: 'recolectores',
                                label: 'Recolectores',
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                id: 'empresas',
                                label: 'Empresas',
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                id: 'frecuentes',
                                label: 'Frecuentes',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 6. Listado de Vendedores (CRUD Cards)
                        if (filteredSellers.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: 28,
                              horizontal: 16,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfacePure,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.borderWarm),
                            ),
                            child: const Center(
                              child: Text(
                                'No hay vendedores que coincidan con el filtro.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.brandMuted,
                                ),
                              ),
                            ),
                          )
                        else
                          ...filteredSellers.map((seller) {
                            final sellerPurchases = purchases
                                .where((p) =>
                                    (p.supplierName ?? '')
                                        .trim()
                                        .toLowerCase() ==
                                    seller.name.trim().toLowerCase())
                                .toList()
                              ..sort((a, b) =>
                                  b.purchaseDate.compareTo(a.purchaseDate));

                            final lastPurchase = sellerPurchases.firstOrNull;
                            final lastActivity = lastPurchase != null
                                ? 'Última compra: ${DateFormatter.formatDate(lastPurchase.purchaseDate)} ${DateFormatter.formatTime12h(lastPurchase.purchaseDate)}'
                                : (seller.phone.isNotEmpty
                                    ? 'Tel: ${seller.phone}'
                                    : 'Registrado en catálogo local');

                            final typePrefix = seller.sellerType == 'empresa'
                                ? 'Empresa Proveedora'
                                : (seller.sellerType == 'particular'
                                    ? 'Vendedor Particular'
                                    : 'Recolector Independiente');
                            final subtitle = seller.zone.isNotEmpty
                                ? '$typePrefix • ${seller.zone}'
                                : typePrefix;

                            final paymentLabel =
                                seller.preferredPayment == 'SPEI_TRANSFER'
                                    ? 'Transferencia SPEI'
                                    : 'Efectivo / Caja';

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: SellerCatalogCard(
                                code: seller.code,
                                name: seller.name,
                                sellerType: seller.sellerType,
                                subtitleText: subtitle,
                                primaryMaterial: seller.primaryMaterial,
                                tariffLabel: seller.tariffLabel,
                                isPreferentialTariff: seller.tariffLabel
                                    .toLowerCase()
                                    .contains('preferencial'),
                                lastActivityLabel: lastActivity,
                                paymentMethodLabel: paymentLabel,
                                isActive: seller.isActive,
                                isFrequent: seller.isFrequent,
                                onToggleFrequent: () => _toggleFrequent(seller),
                                onHistoryTap: () => _openSellerHistorySheet(
                                  context,
                                  seller,
                                  sellerPurchases,
                                ),
                                onEditTap: () => _openSellerFormModal(
                                  context,
                                  existing: seller,
                                ),
                                onDeleteTap: () => _confirmDeactivateSeller(
                                  context,
                                  seller,
                                  hasPurchases: sellerPurchases.isNotEmpty,
                                ),
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // ── Toast Contextual Flotante ────────────────────────────────────
            if (_toastMessage != null)
              Positioned(
                top: 76,
                left: 24,
                right: 24,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandDarkSurface,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: const [AppShadows.cardDark],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _toastIsError
                            ? Icons.warning_rounded
                            : Icons.check_circle_rounded,
                        size: 18,
                        color: _toastIsError
                            ? const Color(0xFFF87171)
                            : AppColors.brandYellow,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _toastMessage!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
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

      // ── Cápsula Inferior Flotante Obligatoria (Admin activo = index 1) ──────
      bottomNavigationBar: FloatingAmberBottomNav(
        currentIndex: 1,
        onTabSelected: (index) {
          Navigator.of(context).popUntil((route) => route.isFirst);
          widget.onNavigateTab?.call(index);
        },
        onAddPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const NewPurchaseScreen()),
          );
        },
      ),
    );
  }

  Widget _buildMetricCard({
    required String label,
    required String value,
    required Widget badgeWidget,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderWarm, width: 1),
        boxShadow: const [AppShadows.soft],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.brandMuted,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.brandDarkSurface,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 6),
          badgeWidget,
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String id,
    required String label,
  }) {
    final selected = _selectedFilter == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandYellow : AppColors.surfacePure,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.brandYellow : AppColors.borderWarm,
            width: 1,
          ),
          boxShadow: selected ? const [AppShadows.soft] : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.brandDarkSurface : AppColors.brandMuted,
          ),
        ),
      ),
    );
  }

  Future<void> _toggleFrequent(_SellerRecord seller) async {
    final updated = _sellers.map((s) {
      if (s.id != seller.id) return s;
      return s.copyWith(
        isFrequent: !s.isFrequent,
        updatedAt: DateTime.now(),
      );
    }).toList();

    await _persistSellers(updated);
    _showToast(
      !seller.isFrequent
          ? '${seller.name} marcado como frecuente'
          : '${seller.name} quitado de frecuentes',
    );
  }

  // ── Modal Alta / Edición de Vendedor (Kinetic Amber MVP) ──────────────────
  void _openSellerFormModal(BuildContext context, {_SellerRecord? existing}) {
    final isEdit = existing != null;
    final nextNum = _sellers.length + 1;
    final suggestedCode = 'VEND-${nextNum.toString().padLeft(3, '0')}';

    SellerFormModal.show(
      context,
      isEdit: isEdit,
      initialCode: existing?.code ?? suggestedCode,
      initialName: existing?.name ?? '',
      initialPhone: existing?.phone ?? '',
      initialSellerType: existing?.sellerType ?? 'recolector',
      initialZone: existing?.zone ?? 'Zona Norte',
      initialPrimaryMaterial: existing?.primaryMaterial ?? 'Cobre / Bronce',
      initialTariffLabel: existing?.tariffLabel ?? 'Tarifa Estándar (Día)',
      initialPreferredPayment: existing?.preferredPayment ?? 'CASH',
      initialIsFrequent: existing?.isFrequent ?? false,
      initialIsActive: existing?.isActive ?? true,
      initialNotes: existing?.notes ?? '',
      suggestedNewCode: suggestedCode,
      onSave: (result) async {
        final now = DateTime.now();
        List<_SellerRecord> updated;

        if (!result.isNewRecord && existing != null) {
          updated = _sellers.map((s) {
            if (s.id != existing.id) return s;
            return s.copyWith(
              code: result.code,
              name: result.name,
              phone: result.phone,
              zone: result.zone,
              primaryMaterial: result.primaryMaterial,
              sellerType: result.sellerType,
              tariffLabel: result.tariffLabel,
              preferredPayment: result.preferredPayment,
              notes: result.notes,
              isFrequent: result.isFrequent,
              updatedAt: now,
            );
          }).toList();
        } else {
          final newSeller = _SellerRecord(
            id: 'sel-${now.millisecondsSinceEpoch}',
            code: result.code,
            name: result.name,
            phone: result.phone,
            zone: result.zone,
            primaryMaterial: result.primaryMaterial,
            sellerType: result.sellerType,
            tariffLabel: result.tariffLabel,
            preferredPayment: result.preferredPayment,
            notes: result.notes,
            isFrequent: result.isFrequent,
            isActive: true,
            createdAt: now,
            updatedAt: now,
          );
          updated = [newSeller, ..._sellers];
        }

        await _persistSellers(
          updated,
          changeSummary: result.isNewRecord
              ? 'Último cambio: Vendedor "${result.name}" registrado'
              : 'Último cambio: Vendedor "${result.name}" actualizado',
        );

        _showToast(
          result.isNewRecord
              ? 'Vendedor registrado: ${result.name}'
              : 'Vendedor guardado correctamente',
        );
      },
    );
  }

  // ── Hoja de Historial de Compras del Vendedor ──────────────────────────────
  void _openSellerHistorySheet(
    BuildContext context,
    _SellerRecord seller,
    List<PurchaseItem> sellerPurchases,
  ) {
    final totalSpent = sellerPurchases.fold<double>(
      0.0,
      (sum, p) => sum + p.totalCost,
    );
    final totalNetKg = sellerPurchases.fold<double>(
      0.0,
      (sum, p) => sum + p.netQuantity,
    );

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfacePure,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderWarm,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Historial • ${seller.code}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandDarkSurface,
                ),
              ),
              Text(
                seller.name,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.brandMuted,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBackground,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderWarm),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'COMPRAS PAGADAS',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandMuted,
                          ),
                        ),
                        Text(
                          '${sellerPurchases.length} tickets • ${totalNetKg.toStringAsFixed(1)} kg',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandDarkSurface,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      NumberFormatter.formatCurrency(totalSpent),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandDarkSurface,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (sellerPurchases.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Aún no hay tickets de compra registrados para este vendedor.',
                    style: TextStyle(fontSize: 12, color: AppColors.brandMuted),
                  ),
                )
              else
                ...sellerPurchases.take(4).map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${p.materialType.displayName} • ${p.netQuantity.toStringAsFixed(2)} kg',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                  ),
                                  Text(
                                    '${DateFormatter.formatDate(p.purchaseDate)} ${DateFormatter.formatTime12h(p.purchaseDate)}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.brandMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              NumberFormatter.formatCurrency(p.totalCost),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandDarkSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }

  // ── Baja Lógica (`is_active = false`) sin borrado físico ───────────────────
  void _confirmDeactivateSeller(
    BuildContext context,
    _SellerRecord seller, {
    required bool hasPurchases,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surfacePure,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '¿Desactivar vendedor?',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.brandDarkSurface,
          ),
        ),
        content: Text(
          hasPurchases
              ? '"${seller.name}" tiene tickets pagados registrados. Se marcará como inactivo (borrado lógico) para conservar el historial intacto.'
              : 'Se desactivará "${seller.name}" del catálogo activo (borrado lógico sin alterar historial).',
          style: const TextStyle(fontSize: 13, color: AppColors.brandMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: AppColors.brandMuted),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final updated = _sellers.map((s) {
                if (s.id != seller.id) return s;
                return s.copyWith(isActive: false, updatedAt: DateTime.now());
              }).toList();

              await _persistSellers(
                updated,
                changeSummary:
                    'Último cambio: Vendedor "${seller.name}" desactivado',
              );

              if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
              _showToast('${seller.name} desactivado del catálogo.');
            },
            child: const Text('Desactivar'),
          ),
        ],
      ),
    );
  }
}
