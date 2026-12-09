import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/floating_nav_bar.dart';
import '../../../dashboard/presentation/widgets/operator_header.dart';
import '../../../purchases/presentation/screens/new_purchase_screen.dart';
import '../widgets/buyer_catalog_card.dart';
import '../widgets/buyer_form_modal.dart';

/// Modelo local del catálogo de compradores (`buyers` MVP v1.0).
/// En MatApp MVP, un comprador es el cliente o fundición a quien se entrega material.
class _BuyerRecord {
  final String id;
  final String code;
  final String name;
  final String phone;
  final String notes;
  final String buyerType; // 'fundicion' | 'siderurgica' | 'cliente'
  final String zone;
  final String packagingPreference; // ej. 'Costal / Paca', 'Tambor / Cubo'
  final bool isPriority;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const _BuyerRecord({
    required this.id,
    required this.code,
    required this.name,
    this.phone = '',
    this.notes = '',
    this.buyerType = 'fundicion',
    this.zone = 'Parque Industrial',
    this.packagingPreference = 'Costal / Paca',
    this.isPriority = false,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  _BuyerRecord copyWith({
    String? code,
    String? name,
    String? phone,
    String? notes,
    String? buyerType,
    String? zone,
    String? packagingPreference,
    bool? isPriority,
    bool? isActive,
    DateTime? updatedAt,
  }) {
    return _BuyerRecord(
      id: id,
      code: code ?? this.code,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
      buyerType: buyerType ?? this.buyerType,
      zone: zone ?? this.zone,
      packagingPreference: packagingPreference ?? this.packagingPreference,
      isPriority: isPriority ?? this.isPriority,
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
        'buyerType': buyerType,
        'zone': zone,
        'packagingPreference': packagingPreference,
        'isPriority': isPriority,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory _BuyerRecord.fromJson(Map<String, dynamic> json, int indexFallback) {
    final name = (json['name'] as String? ?? '').trim();
    final notes = (json['notes'] as String? ?? '').trim();
    final lower = '${name.toLowerCase()} ${notes.toLowerCase()}';

    final inferredType = json['buyerType'] as String? ??
        (lower.contains('sider')
            ? 'siderurgica'
            : lower.contains('fundici')
                ? 'fundicion'
                : 'cliente');

    final inferredPackaging = json['packagingPreference'] as String? ??
        (lower.contains('paca') || lower.contains('costal')
            ? 'Costal / Paca'
            : lower.contains('tambor') || lower.contains('cubo')
                ? 'Tambor / Cubo'
                : 'Paca / Atado');

    final now = DateTime.now();
    return _BuyerRecord(
      id: json['id'] as String? ?? 'buy-${indexFallback + 1}',
      code: json['code'] as String? ??
          'COMP-${(indexFallback + 1).toString().padLeft(3, '0')}',
      name: name,
      phone: json['phone'] as String? ?? '',
      notes: notes,
      buyerType: inferredType,
      zone: json['zone'] as String? ??
          (inferredType == 'fundicion'
              ? 'Zona Industrial Norte'
              : 'Parque Industrial'),
      packagingPreference: inferredPackaging,
      isPriority: json['isPriority'] as bool? ?? (indexFallback == 0),
      isActive: json['isActive'] as bool? ?? true,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ?? now,
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? now,
    );
  }
}

class BuyersCatalogScreen extends ConsumerStatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const BuyersCatalogScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  ConsumerState<BuyersCatalogScreen> createState() =>
      _BuyersCatalogScreenState();
}

class _BuyersCatalogScreenState extends ConsumerState<BuyersCatalogScreen> {
  static const String _buyersStorageKey = 'mvp_catalog_buyers_v1';
  static const String _lastCatalogChangeKey = 'mvp_catalog_last_change_v1';

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'all'; // all, fundicion, siderurgica, cliente, priority
  List<_BuyerRecord> _buyers = const [];

  String? _toastMessage;
  bool _toastIsError = false;
  Timer? _toastTimer;

  @override
  void initState() {
    super.initState();
    _loadBuyers();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBuyers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_buyersStorageKey);

    List<_BuyerRecord> parsed;
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      parsed = [
        for (int i = 0; i < decoded.length; i++)
          _BuyerRecord.fromJson(decoded[i] as Map<String, dynamic>, i),
      ];
    } else {
      final now = DateTime.now();
      parsed = [
        _BuyerRecord(
          id: 'buy-1',
          code: 'COMP-001',
          name: 'Fundición Industrial del Norte',
          phone: '81 9000 1100',
          notes: 'Destino principal de cobre y bronce en pacas/costales (0% merma)',
          buyerType: 'fundicion',
          zone: 'Zona Industrial Norte',
          packagingPreference: 'Costal / Paca',
          isPriority: true,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ),
        _BuyerRecord(
          id: 'buy-2',
          code: 'COMP-002',
          name: 'Siderúrgica Metálica Central',
          phone: '81 9000 2200',
          notes: 'Recepción de acero y aluminio limpio en tambor o cubo (0% merma)',
          buyerType: 'siderurgica',
          zone: 'Parque Industrial',
          packagingPreference: 'Tambor / Cubo',
          isPriority: false,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ),
      ];
      await prefs.setString(
        _buyersStorageKey,
        jsonEncode(parsed.map((e) => e.toJson()).toList()),
      );
    }

    if (!mounted) return;
    setState(() => _buyers = parsed);
  }

  Future<void> _persistBuyers(
    List<_BuyerRecord> updated, {
    String? changeSummary,
  }) async {
    setState(() => _buyers = updated);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _buyersStorageKey,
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

  String _computeInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'CM';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'fundicion':
        return 'Fundición';
      case 'siderurgica':
        return 'Siderúrgica';
      case 'cliente':
      default:
        return 'Cliente Directo';
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeBuyers = _buyers.where((b) => b.isActive).toList();
    final int totalActive = activeBuyers.length;
    final int foundryCount =
        activeBuyers.where((b) => b.buyerType == 'fundicion').length;
    final int steelMillCount =
        activeBuyers.where((b) => b.buyerType == 'siderurgica').length;
    final int clientCount =
        activeBuyers.where((b) => b.buyerType == 'cliente').length;
    final int priorityCount = activeBuyers.where((b) => b.isPriority).length;

    final query = _searchQuery.toLowerCase().trim();
    final filteredBuyers = activeBuyers.where((buyer) {
      if (_selectedFilter == 'fundicion' && buyer.buyerType != 'fundicion') {
        return false;
      }
      if (_selectedFilter == 'siderurgica' &&
          buyer.buyerType != 'siderurgica') {
        return false;
      }
      if (_selectedFilter == 'cliente' && buyer.buyerType != 'cliente') {
        return false;
      }
      if (_selectedFilter == 'priority' && !buyer.isPriority) {
        return false;
      }

      if (query.isEmpty) return true;
      return buyer.name.toLowerCase().contains(query) ||
          buyer.code.toLowerCase().contains(query) ||
          buyer.phone.toLowerCase().contains(query) ||
          buyer.zone.toLowerCase().contains(query) ||
          buyer.notes.toLowerCase().contains(query);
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
                    '$totalActive compradores activos en catálogo local',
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
                        // 1. Navegación contextual (← Catálogos | N Compradores Activos)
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
                                    '$totalActive Compradores Activos',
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

                        // 2. Título y Botón "+ Nuevo"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Catálogo de Compradores',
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
                                    'Clientes y destinos de fundición para entregas',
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
                              onTap: () => _openBuyerFormModal(context),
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

                        // 3. KPI Stats Row (3 Columnas)
                        Row(
                          children: [
                            Expanded(
                              child: _buildKpiCard(
                                label: 'Total',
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
                                  child: const Text(
                                    'Activos',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF065F46),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildKpiCard(
                                label: 'Fundiciones',
                                value: '$foundryCount',
                                badgeWidget: const Text(
                                  'Destino directo',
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
                              child: _buildKpiCard(
                                label: 'Prioritarios',
                                value: '$priorityCount',
                                badgeWidget: const Text(
                                  'Entrega 0% merma',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.brandYellowDeep,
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
                              hintText:
                                  'Buscar comprador, teléfono, folio o destino...',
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
                                id: 'all',
                                label: 'Todos ($totalActive)',
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                id: 'fundicion',
                                label: 'Fundiciones ($foundryCount)',
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                id: 'siderurgica',
                                label: 'Siderúrgicas ($steelMillCount)',
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                id: 'cliente',
                                label: 'Clientes ($clientCount)',
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                id: 'priority',
                                label: 'Prioritarios ($priorityCount)',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 6. Listado de Compradores (CRUD Cards)
                        if (filteredBuyers.isEmpty)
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
                                'No hay compradores que coincidan con el filtro.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.brandMuted,
                                ),
                              ),
                            ),
                          )
                        else
                          ...filteredBuyers.map((buyer) {
                            final category = _typeLabel(buyer.buyerType);
                            final subtitle = buyer.zone.isNotEmpty
                                ? '$category • ${buyer.zone}'
                                : category;
                            final phoneText = buyer.phone.isNotEmpty
                                ? buyer.phone
                                : 'Sin teléfono';
                            final notesText = buyer.notes.isNotEmpty
                                ? buyer.notes
                                : 'Recepción de paquetes limpios (0% merma, sin QR)';

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: BuyerCatalogCard(
                                code: buyer.code,
                                name: buyer.name,
                                initials: _computeInitials(buyer.name),
                                categoryBadge: category,
                                subtitleText: subtitle,
                                packagingLabel: buyer.packagingPreference,
                                phoneLabel: phoneText,
                                notesSummary: notesText,
                                isPriority: buyer.isPriority,
                                isActive: buyer.isActive,
                                onTogglePriority: () => _togglePriority(buyer),
                                onHistoryTap: () =>
                                    _openDeliveriesHistorySheet(context, buyer),
                                onEditTap: () => _openBuyerFormModal(
                                  context,
                                  existing: buyer,
                                ),
                                onDeleteTap: () => _confirmDeactivateBuyer(
                                  context,
                                  buyer,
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

  Widget _buildKpiCard({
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

  Future<void> _togglePriority(_BuyerRecord buyer) async {
    final updated = _buyers.map((b) {
      if (b.id != buyer.id) return b;
      return b.copyWith(
        isPriority: !b.isPriority,
        updatedAt: DateTime.now(),
      );
    }).toList();

    await _persistBuyers(updated);
    _showToast(
      !buyer.isPriority
          ? '${buyer.name} marcado como prioritario'
          : '${buyer.name} quitado de prioritarios',
    );
  }

  // ── Modal Alta / Edición de Comprador (Kinetic Amber MVP) ─────────────────
  void _openBuyerFormModal(BuildContext context, {_BuyerRecord? existing}) {
    final isEdit = existing != null;
    final nextNum = _buyers.length + 1;
    final suggestedCode = 'COMP-${nextNum.toString().padLeft(3, '0')}';

    BuyerFormModal.show(
      context,
      isEdit: isEdit,
      initialCode: existing?.code ?? suggestedCode,
      initialName: existing?.name ?? '',
      initialPhone: existing?.phone ?? '',
      initialBuyerType: existing?.buyerType ?? 'fundicion',
      initialZone: existing?.zone ?? 'Zona Industrial Norte',
      initialPackaging: existing?.packagingPreference ?? 'Costal / Paca',
      initialNotes: existing?.notes ?? '',
      initialIsPriority: existing?.isPriority ?? false,
      initialIsActive: existing?.isActive ?? true,
      suggestedNewCode: suggestedCode,
      onSave: (result) async {
        final now = DateTime.now();
        List<_BuyerRecord> updated;

        if (!result.isNewRecord && existing != null) {
          updated = _buyers.map((b) {
            if (b.id != existing.id) return b;
            return b.copyWith(
              code: result.code,
              name: result.name,
              phone: result.phone,
              zone: result.zone,
              buyerType: result.buyerType,
              packagingPreference: result.packagingPreference,
              notes: result.notes,
              isPriority: result.isPriority,
              isActive: result.isActive,
              updatedAt: now,
            );
          }).toList();
        } else {
          final newBuyer = _BuyerRecord(
            id: 'buy-${now.millisecondsSinceEpoch}',
            code: result.code,
            name: result.name,
            phone: result.phone,
            zone: result.zone,
            buyerType: result.buyerType,
            packagingPreference: result.packagingPreference,
            notes: result.notes,
            isPriority: result.isPriority,
            isActive: result.isActive,
            createdAt: now,
            updatedAt: now,
          );
          updated = [newBuyer, ..._buyers];
        }

        await _persistBuyers(
          updated,
          changeSummary: result.isNewRecord
              ? 'Último cambio: Comprador "${result.name}" registrado'
              : 'Último cambio: Comprador "${result.name}" actualizado',
        );

        _showToast(
          result.isNewRecord
              ? 'Comprador registrado: ${result.name}'
              : 'Comprador guardado correctamente',
        );
      },
    );
  }

  // ── Hoja de Historial de Entregas a Fundición ──────────────────────────────
  void _openDeliveriesHistorySheet(BuildContext context, _BuyerRecord buyer) {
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
                'Entregas • ${buyer.code}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandDarkSurface,
                ),
              ),
              Text(
                buyer.name,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'CONDICIÓN DE ENTREGA MVP',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandMuted,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD1FAE5),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            '0% Merma • Sin QR',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF065F46),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Empaque habitual: ${buyer.packagingPreference}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandDarkSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Actualizado: ${DateFormatter.formatDate(buyer.updatedAt)} ${DateFormatter.formatTime12h(buyer.updatedAt)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.brandMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Los cortes de entrega (ENT-YYYYMMDD-####) asignados a este comprador generan salidas limpias de inventario (`DELIVERY_OUT`) y manifiesto imprimible sin código QR.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.brandMuted,
                  height: 1.4,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Baja Lógica (`is_active = false`) sin borrado físico ───────────────────
  void _confirmDeactivateBuyer(BuildContext context, _BuyerRecord buyer) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surfacePure,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '¿Desactivar comprador?',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.brandDarkSurface,
          ),
        ),
        content: Text(
          'Se desactivará "${buyer.name}" del catálogo activo (borrado lógico sin alterar cortes de entrega históricos).',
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
              final updated = _buyers.map((b) {
                if (b.id != buyer.id) return b;
                return b.copyWith(isActive: false, updatedAt: DateTime.now());
              }).toList();

              await _persistBuyers(
                updated,
                changeSummary:
                    'Último cambio: Comprador "${buyer.name}" desactivado',
              );

              if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
              _showToast('${buyer.name} desactivado del catálogo.');
            },
            child: const Text('Desactivar'),
          ),
        ],
      ),
    );
  }
}
