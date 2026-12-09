import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/floating_nav_bar.dart';
import '../../../../database/app_database.dart';
import '../../../dashboard/presentation/widgets/operator_header.dart';
import '../../../purchases/domain/entities/purchase_item.dart';
import '../../../purchases/presentation/providers/purchases_provider.dart';
import '../../../purchases/presentation/screens/new_purchase_screen.dart';
import '../widgets/catalog_master_card.dart';
import '../widgets/catalogs_summary_hero.dart';
import 'admin_screen.dart';
import 'buyers_catalog_screen.dart';
import 'materials_catalog_screen.dart';
import 'sellers_catalog_screen.dart';

class _CatalogPartnerEntry {
  final String id;
  final String name;
  final String phone;
  final String notes;
  final bool isActive;

  const _CatalogPartnerEntry({
    required this.id,
    required this.name,
    this.phone = '',
    this.notes = '',
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'notes': notes,
        'isActive': isActive,
      };

  factory _CatalogPartnerEntry.fromJson(Map<String, dynamic> json) {
    return _CatalogPartnerEntry(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}

class _CatalogModuleSpec {
  final String id;
  final String title;
  final String description;
  final String searchKeywords;
  final String badgeText;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final Color badgeBg;
  final Color badgeTextColor;
  final Color badgeBorderColor;
  final Color actionAccentColor;
  final Color actionCircleBg;
  final VoidCallback onTap;

  const _CatalogModuleSpec({
    required this.id,
    required this.title,
    required this.description,
    required this.searchKeywords,
    required this.badgeText,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.badgeBg,
    required this.badgeTextColor,
    required this.badgeBorderColor,
    required this.actionAccentColor,
    required this.actionCircleBg,
    required this.onTap,
  });
}

class CatalogsScreen extends ConsumerStatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const CatalogsScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  ConsumerState<CatalogsScreen> createState() => _CatalogsScreenState();
}

class _CatalogsScreenState extends ConsumerState<CatalogsScreen> {
  static const String _sellersStorageKey = 'mvp_catalog_sellers_v1';
  static const String _buyersStorageKey = 'mvp_catalog_buyers_v1';

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _toastMessage;
  Timer? _toastTimer;

  List<_CatalogPartnerEntry> _sellers = const [];
  List<_CatalogPartnerEntry> _buyers = const [];
  DateTime _lastUpdatedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadLocalCatalogEntities();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLocalCatalogEntities() async {
    final prefs = await SharedPreferences.getInstance();

    final sellersJson = prefs.getString(_sellersStorageKey);
    final buyersJson = prefs.getString(_buyersStorageKey);

    List<_CatalogPartnerEntry> loadedSellers;
    if (sellersJson != null && sellersJson.isNotEmpty) {
      final decoded = jsonDecode(sellersJson) as List<dynamic>;
      loadedSellers = decoded
          .map((e) => _CatalogPartnerEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      loadedSellers = const [
        _CatalogPartnerEntry(
          id: 'sel-1',
          name: 'Don Pepe - Chatarra',
          phone: '81 1234 5678',
          notes: 'Recolector frecuente de cobre y bronce',
        ),
        _CatalogPartnerEntry(
          id: 'sel-2',
          name: 'Taller Mecánico El Sol',
          phone: '81 8765 4321',
          notes: 'Aluminio perfil, bote y radiadores',
        ),
        _CatalogPartnerEntry(
          id: 'sel-3',
          name: 'Reciclados San Nicolás',
          phone: '81 2233 4455',
          notes: 'Acero estructural y chatarra mixta',
        ),
      ];
      await prefs.setString(
        _sellersStorageKey,
        jsonEncode(loadedSellers.map((e) => e.toJson()).toList()),
      );
    }

    List<_CatalogPartnerEntry> loadedBuyers;
    if (buyersJson != null && buyersJson.isNotEmpty) {
      final decoded = jsonDecode(buyersJson) as List<dynamic>;
      loadedBuyers = decoded
          .map((e) => _CatalogPartnerEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      loadedBuyers = const [
        _CatalogPartnerEntry(
          id: 'buy-1',
          name: 'Fundición Industrial del Norte',
          phone: '81 9000 1100',
          notes: 'Destino principal de cobre y bronce en pacas/costales',
        ),
        _CatalogPartnerEntry(
          id: 'buy-2',
          name: 'Siderúrgica Metálica Central',
          phone: '81 9000 2200',
          notes: 'Recepción de acero y aluminio limpio (0% merma)',
        ),
      ];
      await prefs.setString(
        _buyersStorageKey,
        jsonEncode(loadedBuyers.map((e) => e.toJson()).toList()),
      );
    }

    if (!mounted) return;
    setState(() {
      _sellers = loadedSellers;
      _buyers = loadedBuyers;
      _lastUpdatedAt = DateTime.now();
    });
  }

  void _showFeedbackToast(String message) {
    _toastTimer?.cancel();
    setState(() => _toastMessage = message);
    _toastTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) {
        setState(() => _toastMessage = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final materialsAsync = ref.watch(adminMaterialsStreamProvider);
    final purchasesAsync = ref.watch(purchasesListStreamProvider);

    final materials = materialsAsync.valueOrNull ?? const <MaterialsTableData>[];
    final purchases = purchasesAsync.valueOrNull ?? const <PurchaseItem>[];
    final activeMaterials = materials.where((m) => m.isActive).toList();

    // Combinamos vendedores del catálogo con proveedores capturados en tickets históricos
    final sellerNamesSet = <String>{
      for (final s in _sellers.where((s) => s.isActive)) s.name.trim(),
      for (final p in purchases)
        if (p.supplierName != null && p.supplierName!.trim().isNotEmpty)
          p.supplierName!.trim(),
    };

    final int materialsCount = activeMaterials.isNotEmpty ? activeMaterials.length : 4;
    final int sellersCount = sellerNamesSet.isNotEmpty ? sellerNamesSet.length : _sellers.length;
    final int buyersCount = _buyers.where((b) => b.isActive).length;

    final catalogModules = <_CatalogModuleSpec>[
      _CatalogModuleSpec(
        id: 'materials',
        title: 'Catálogo de Materiales',
        description: 'Cobre, Bronce, Aluminio, Acero, clasificaciones y merma base.',
        searchKeywords:
            'materiales clasificaciones cobre bronce aluminio acero calidades chatarreria metales $materialsCount bases',
        badgeText: '$materialsCount Bases',
        icon: Icons.view_in_ar_rounded,
        iconBg: AppColors.brandYellowLight, // #FEF1D8
        iconColor: AppColors.brandYellowDeep,
        badgeBg: AppColors.brandYellowLight,
        badgeTextColor: AppColors.brandYellowDeep,
        badgeBorderColor: AppColors.brandYellow.withValues(alpha: 0.30),
        actionAccentColor: AppColors.brandYellowDeep,
        actionCircleBg: AppColors.brandYellowLight,
        onTap: () {
          _showFeedbackToast('Accediendo a Catálogo de Materiales...');
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MaterialsCatalogScreen(
                onNavigateTab: widget.onNavigateTab,
              ),
            ),
          );
        },
      ),
      _CatalogModuleSpec(
        id: 'sellers',
        title: 'Catálogo de Vendedores',
        description: 'Proveedores de material, recolectores y teléfonos de contacto.',
        searchKeywords:
            'vendedores proveedores camion recolector recicladores chatarreros contactos $sellersCount reg',
        badgeText: '$sellersCount Reg.',
        icon: Icons.local_shipping_rounded,
        iconBg: AppColors.brandDarkSurface, // #141E38
        iconColor: AppColors.brandYellow,
        badgeBg: const Color(0xFFF1F5F9),
        badgeTextColor: AppColors.brandDarkSurface,
        badgeBorderColor: const Color(0xFFE2E8F0),
        actionAccentColor: AppColors.brandDarkSurface,
        actionCircleBg: const Color(0xFFF1F5F9),
        onTap: () async {
          _showFeedbackToast('Accediendo a Catálogo de Vendedores...');
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => SellersCatalogScreen(
                onNavigateTab: widget.onNavigateTab,
              ),
            ),
          );
          if (mounted) {
            await _loadLocalCatalogEntities();
          }
        },
      ),
      _CatalogModuleSpec(
        id: 'buyers',
        title: 'Catálogo de Compradores',
        description: 'Clientes y destinos de fundición a quienes se entrega material.',
        searchKeywords:
            'compradores clientes fundicion destinos entregas receptores $buyersCount activos',
        badgeText: '$buyersCount Destinos',
        icon: Icons.badge_rounded,
        iconBg: const Color(0xFFECFDF5), // #ECFDF5
        iconColor: const Color(0xFF047857), // emerald-700
        badgeBg: const Color(0xFFECFDF5),
        badgeTextColor: const Color(0xFF065F46), // emerald-800
        badgeBorderColor: const Color(0xFFA7F3D0), // emerald-200
        actionAccentColor: const Color(0xFF047857),
        actionCircleBg: const Color(0xFFECFDF5),
        onTap: () async {
          _showFeedbackToast('Accediendo a Catálogo de Compradores...');
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BuyersCatalogScreen(
                onNavigateTab: widget.onNavigateTab,
              ),
            ),
          );
          if (mounted) {
            await _loadLocalCatalogEntities();
          }
        },
      ),
    ];

    final normalizedQuery = _searchQuery.toLowerCase().trim();
    final visibleModules = normalizedQuery.isEmpty
        ? catalogModules
        : catalogModules.where((m) {
            return m.title.toLowerCase().contains(normalizedQuery) ||
                m.description.toLowerCase().contains(normalizedQuery) ||
                m.searchKeywords.toLowerCase().contains(normalizedQuery);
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
                  onNotificationTap: () => _showFeedbackToast(
                    'Base local SQLite sincronizada ($materialsCount materiales activos)',
                  ),
                ),

                // ── Contenido Desplazable de Catálogos Operativos ────────────
                Expanded(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 126),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Sub-Header: Botón "Volver a Admin" + Pill "Base Local Activa"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.of(context).pop(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.surfacePure,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: AppColors.borderWarm, width: 1),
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
                                    SizedBox(width: 6),
                                    Text(
                                      'Volver a Admin',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.brandDarkSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: const Color(0xFFA7F3D0).withValues(alpha: 0.85),
                                    width: 1,
                                  ),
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
                                    const Flexible(
                                      child: Text(
                                        'Base Local Activa',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF065F46),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // 2. Título de Sección + Badge "Activo"
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: const [
                                      Icon(
                                        Icons.folder_shared_rounded,
                                        color: AppColors.brandYellow,
                                        size: 22,
                                      ),
                                      SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          'Catálogos Operativos',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.brandDarkSurface,
                                            letterSpacing: -0.4,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  const Text(
                                    'Maestros centrales y entidades activas para compra y pesaje',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.brandMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.brandYellowLight,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: AppColors.brandYellow.withValues(alpha: 0.30),
                                  width: 1,
                                ),
                              ),
                              child: const Text(
                                'Activo',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandYellowDeep,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 3. Buscador Estilizado Interactivo
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfacePure,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderWarm, width: 1),
                            boxShadow: const [AppShadows.soft],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (val) => setState(() => _searchQuery = val),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.brandDarkSurface,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              border: InputBorder.none,
                              hintText: 'Buscar catálogo (cobre, vendedor, comprador...)',
                              hintStyle: const TextStyle(
                                fontSize: 12,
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
                                        Icons.close_rounded,
                                        size: 18,
                                        color: AppColors.brandMuted,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 4. Hero de Resumen: Tarjeta Azul Marino Profundo (#1D2B4F)
                        CatalogsSummaryHero(
                          materialsCount: materialsCount,
                          sellersCount: sellersCount,
                          buyersCount: buyersCount,
                          lastUpdatedTime: DateFormatter.formatTime12h(_lastUpdatedAt),
                        ),
                        const SizedBox(height: 14),

                        // 5. Subtítulo de Catálogos Principales
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Catálogos Principales',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandDarkSurface,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              Text(
                                '${visibleModules.length} ${visibleModules.length == 1 ? 'módulo activo' : 'módulos activos'}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.brandMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),

                        // 6. Cuadrícula 2 Columnas o Estado de Búsqueda Vacía
                        if (visibleModules.isEmpty)
                          _buildEmptySearchState()
                        else
                          _buildTwoColumnCatalogsGrid(visibleModules),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // ── Toast Contextual Flotante (idéntico a #catalogToast del HTML) ─
            if (_toastMessage != null)
              Positioned(
                left: 28,
                right: 28,
                bottom: 96,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                  decoration: BoxDecoration(
                    color: AppColors.brandDarkSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF334155)),
                    boxShadow: const [AppShadows.cardDark],
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.brandYellow,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _toastMessage!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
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
          if (index == 1) {
            Navigator.of(context).pop();
            return;
          }
          Navigator.of(context).pop();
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

  Widget _buildTwoColumnCatalogsGrid(List<_CatalogModuleSpec> modules) {
    final rows = <Widget>[];
    for (int i = 0; i < modules.length; i += 2) {
      final first = modules[i];
      final second = (i + 1 < modules.length) ? modules[i + 1] : null;

      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: (i + 2 < modules.length) ? 12 : 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CatalogMasterCard(
                  icon: first.icon,
                  iconBg: first.iconBg,
                  iconColor: first.iconColor,
                  badgeText: first.badgeText,
                  badgeBg: first.badgeBg,
                  badgeTextColor: first.badgeTextColor,
                  badgeBorderColor: first.badgeBorderColor,
                  title: first.title,
                  description: first.description,
                  actionAccentColor: first.actionAccentColor,
                  actionCircleBg: first.actionCircleBg,
                  onTap: first.onTap,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: second != null
                    ? CatalogMasterCard(
                        icon: second.icon,
                        iconBg: second.iconBg,
                        iconColor: second.iconColor,
                        badgeText: second.badgeText,
                        badgeBg: second.badgeBg,
                        badgeTextColor: second.badgeTextColor,
                        badgeBorderColor: second.badgeBorderColor,
                        title: second.title,
                        description: second.description,
                        actionAccentColor: second.actionAccentColor,
                        actionCircleBg: second.actionCircleBg,
                        onTap: second.onTap,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _buildEmptySearchState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderWarm, width: 1),
        boxShadow: const [AppShadows.soft],
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.brandYellowLight,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.search_off_rounded,
                size: 24,
                color: AppColors.brandYellowDeep,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'No se encontraron catálogos',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.brandDarkSurface,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Prueba con palabras como "cobre", "vendedor" o "comprador".',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.brandMuted,
            ),
          ),
        ],
      ),
    );
  }
}
