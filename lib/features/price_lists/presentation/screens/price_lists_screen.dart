import 'dart:async';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/database/mvp_repository.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/utils/uuid_generator.dart';
import '../../../../core/widgets/floating_nav_bar.dart';
import '../../../dashboard/presentation/widgets/operator_header.dart';
import '../../../purchases/presentation/screens/new_purchase_screen.dart';
import '../widgets/price_list_card.dart';
import '../widgets/price_list_published_modal.dart';
import '../widgets/price_list_step1_modal.dart';
import '../widgets/price_list_step2_modal.dart';
import '../widgets/price_list_step3_modal.dart';

/// Modelo local de lista de precios (`price_lists` + `price_list_items` MVP v1.0).
/// Almacena precios estrictamente en centavos enteros (`price_per_kg_cents`).
class _PriceListRecord {
  final String id;
  final String folio; // LST-####
  final String name;
  final String description;
  final String? clonedFromFolio;
  final bool isDefault;
  final bool isActive;
  final Map<String, int> pricesPerKgCents;
  final DateTime createdAt;
  final DateTime updatedAt;

  const _PriceListRecord({
    required this.id,
    required this.folio,
    required this.name,
    this.description = '',
    this.clonedFromFolio,
    required this.isDefault,
    this.isActive = true,
    required this.pricesPerKgCents,
    required this.createdAt,
    required this.updatedAt,
  });

  _PriceListRecord copyWith({
    String? name,
    String? description,
    String? clonedFromFolio,
    bool? isDefault,
    bool? isActive,
    Map<String, int>? pricesPerKgCents,
    DateTime? updatedAt,
  }) {
    return _PriceListRecord(
      id: id,
      folio: folio,
      name: name ?? this.name,
      description: description ?? this.description,
      clonedFromFolio: clonedFromFolio ?? this.clonedFromFolio,
      isDefault: isDefault ?? this.isDefault,
      isActive: isActive ?? this.isActive,
      pricesPerKgCents: pricesPerKgCents ?? this.pricesPerKgCents,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'folio': folio,
        'name': name,
        'description': description,
        'clonedFromFolio': clonedFromFolio,
        'isDefault': isDefault,
        'isActive': isActive,
        'pricesPerKgCents': pricesPerKgCents,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

}

class PriceListsScreen extends ConsumerStatefulWidget {
  final ValueChanged<int>? onNavigateTab;
  final bool isRootTab;

  const PriceListsScreen({
    super.key,
    this.onNavigateTab,
    this.isRootTab = false,
  });

  @override
  ConsumerState<PriceListsScreen> createState() => _PriceListsScreenState();
}

class _PriceListsScreenState extends ConsumerState<PriceListsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'all'; // all, active, archived
  List<_PriceListRecord> _lists = const [];
  List<CatalogMaterial> _catalogMaterials = const [];
  Map<String, String> _classificationNameById = const {};
  final Map<String, int> _defaultPurchasePricesByMaterialId = {};
  final Map<String, int> _salePricesByMaterialId = {};

  String? _toastMessage;
  bool _toastIsError = false;
  Timer? _toastTimer;

  @override
  void initState() {
    super.initState();
    _loadPriceLists();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPriceLists() async {
    final repo = ref.read(mvpRepositoryProvider);
    final db = ref.read(databaseProvider);
    final catalogMats = await repo.getCatalogMaterials();
    final classifications = await repo.getMaterialClassifications();
    final legacyMats = await db.select(db.materialsTable).get();

    final legacyPriceByName = <String, int>{
      for (final lm in legacyMats)
        lm.name.trim().toLowerCase(): (lm.defaultPricePerUnit * 100).round(),
    };

    _defaultPurchasePricesByMaterialId.clear();
    _salePricesByMaterialId.clear();
    for (final m in catalogMats) {
      final legacyCents = legacyPriceByName[m.name.trim().toLowerCase()] ?? 0;
      _defaultPurchasePricesByMaterialId[m.id] = legacyCents;
      _salePricesByMaterialId[m.id] = m.salePricePerKgCents;
    }

    final aggregates = await repo.getPriceLists();
    var parsed = aggregates.map((agg) {
      return _PriceListRecord(
        id: agg.list.id,
        folio: agg.list.folio,
        name: agg.list.name,
        description: agg.list.description ?? '',
        clonedFromFolio: agg.clonedFromFolio,
        isDefault: agg.list.isDefault,
        isActive: agg.list.isActive,
        pricesPerKgCents: Map<String, int>.from(agg.pricesPerKgCents),
        createdAt: DateTime.tryParse(agg.list.createdAt) ?? DateTime.now(),
        updatedAt: DateTime.tryParse(agg.list.updatedAt) ?? DateTime.now(),
      );
    }).toList();

    // Integridad MVP: garantizar exactamente una lista activa predeterminada
    if (parsed.isNotEmpty &&
        !parsed.any((l) => l.isDefault && l.isActive)) {
      final firstActiveIdx = parsed.indexWhere((l) => l.isActive);
      final targetIdx = firstActiveIdx >= 0 ? firstActiveIdx : 0;
      await repo.setDefaultPriceList(parsed[targetIdx].id);
      parsed = [
        for (int i = 0; i < parsed.length; i++)
          parsed[i].copyWith(
            isDefault: i == targetIdx,
            isActive: i == targetIdx ? true : parsed[i].isActive,
          ),
      ];
    }

    if (!mounted) return;
    setState(() {
      _catalogMaterials = catalogMats;
      _classificationNameById = {for (final c in classifications) c.id: c.name};
      _lists = parsed;
    });
  }

  ({String symbol, String filterKey, Color bg, Color fg}) _resolveMaterialStyle(
    CatalogMaterial m,
  ) {
    final name = m.name.toLowerCase();
    final icon = (m.iconName ?? '').toLowerCase();
    if (icon == 'bolt' || name.contains('cobre')) {
      return (
        symbol: 'Cu',
        filterKey: 'cobre',
        bg: const Color(0xFFFFDDAE),
        fg: const Color(0xFF281800),
      );
    }
    if (icon == 'hexagon' || name.contains('bronce')) {
      return (
        symbol: 'Br',
        filterKey: 'bronce',
        bg: const Color(0xFFFDE6B8),
        fg: const Color(0xFF684600),
      );
    }
    if (icon == 'view_in_ar' || name.contains('aluminio') || name.contains('perfil')) {
      return (
        symbol: 'Al',
        filterKey: 'aluminio',
        bg: const Color(0xFFDAE2FF),
        fg: const Color(0xFF0A1A3D),
      );
    }
    if (icon == 'precision_manufacturing' || name.contains('acero') || name.contains('hierro')) {
      return (
        symbol: 'Fe',
        filterKey: 'acero',
        bg: const Color(0xFFE2E8F0),
        fg: const Color(0xFF141E38),
      );
    }
    final clean = m.name.trim();
    final sym = clean.length >= 2
        ? '${clean[0].toUpperCase()}${clean[1].toLowerCase()}'
        : (clean.isEmpty ? 'MT' : clean.toUpperCase());
    return (
      symbol: sym,
      filterKey: 'all',
      bg: const Color(0xFFFEF3C7),
      fg: const Color(0xFF7F5600),
    );
  }

  List<CalibrationMaterialMeta> _buildCalibrationMaterials() {
    return _catalogMaterials.map((m) {
      final style = _resolveMaterialStyle(m);
      final code = (m.code ?? '').trim();
      return CalibrationMaterialMeta(
        key: m.id,
        symbol: style.symbol,
        code: code.isNotEmpty ? '#$code' : '#MAT',
        name: m.name,
        category: _classificationNameById[m.classificationId] ?? 'No Ferrosos',
        filterKey: style.filterKey,
        defaultShrinkagePct: m.defaultShrinkagePct,
        symbolBg: style.bg,
        symbolFg: style.fg,
      );
    }).toList();
  }

  List<ReviewMaterialMeta> _buildReviewMaterials() {
    return _catalogMaterials.map((m) {
      final style = _resolveMaterialStyle(m);
      final code = (m.code ?? '').trim();
      return ReviewMaterialMeta(
        key: m.id,
        badge: code.isNotEmpty ? code : style.symbol,
        name: m.name,
        badgeBg: style.bg,
        badgeFg: style.fg,
      );
    }).toList();
  }

  int? _copperReferenceCents(Map<String, int> prices) {
    for (final m in _catalogMaterials) {
      final code = (m.code ?? '').toUpperCase();
      final name = m.name.toLowerCase();
      if (code.startsWith('CU') || name.contains('cobre')) {
        final cents = prices[m.id];
        if (cents != null) return cents;
      }
    }
    return prices.values.firstOrNull;
  }

  Map<String, int> _mergedPricesWithCatalogDefaults(Map<String, int>? existing) {
    final merged = Map<String, int>.from(_defaultPurchasePricesByMaterialId);
    if (existing != null) {
      merged.addAll(existing);
    }
    return merged;
  }

  Future<void> _persistPriceLists(
    List<_PriceListRecord> updated, {
    String? changeSummary,
  }) async {
    setState(() => _lists = updated);
    final repo = ref.read(mvpRepositoryProvider);
    final idByFolio = {for (final l in updated) l.folio: l.id};
    for (final l in updated) {
      final dbPrices = <String, int>{};
      for (final entry in l.pricesPerKgCents.entries) {
        if (UuidGenerator.isValid(entry.key)) {
          dbPrices[entry.key] = entry.value;
        }
      }
      await repo.savePriceList(
        id: l.id,
        folio: l.folio,
        name: l.name,
        description: l.description,
        clonedFromId:
            l.clonedFromFolio != null ? idByFolio[l.clonedFromFolio!] : null,
        isDefault: l.isDefault,
        isActive: l.isActive,
        pricesPerKgCents: dbPrices,
      );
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

  String _nextFolio() {
    final nextNum = _lists.length + 1;
    return 'LST-${nextNum.toString().padLeft(4, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final activeLists = _lists.where((l) => l.isActive).toList();
    final archivedLists = _lists.where((l) => !l.isActive).toList();
    final defaultList =
        activeLists.where((l) => l.isDefault).firstOrNull ??
            activeLists.firstOrNull;

    final query = _searchQuery.toLowerCase().trim();
    final filteredLists = _lists.where((list) {
      if (_selectedFilter == 'active' && !list.isActive) return false;
      if (_selectedFilter == 'archived' && list.isActive) return false;

      if (query.isEmpty) return true;
      return list.name.toLowerCase().contains(query) ||
          list.folio.toLowerCase().contains(query) ||
          list.description.toLowerCase().contains(query);
    }).toList()
      ..sort((a, b) {
        if (a.isDefault != b.isDefault) return a.isDefault ? -1 : 1;
        if (a.isActive != b.isActive) return a.isActive ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });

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
                    '${activeLists.length} listas vigentes • 1 predeterminada activa',
                  ),
                ),

                // ── Contenido Desplazable ────────────────────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 126),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Fila superior: ← Admin + Pill Lista Activa + Historial
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!widget.isRootTab) ...[
                                  GestureDetector(
                                    onTap: () => Navigator.of(context).pop(),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfacePure,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color: AppColors.borderWarm,
                                        ),
                                        boxShadow: const [AppShadows.soft],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: const [
                                          Icon(
                                            Icons.arrow_back_rounded,
                                            size: 15,
                                            color: AppColors.brandDarkSurface,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'Admin',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.brandDarkSurface,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECFDF5),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: const Color(0xFFA7F3D0),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 7,
                                        height: 7,
                                        decoration: const BoxDecoration(
                                          color: AppColors.success,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      const Text(
                                        '1 Lista Default Activa',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF065F46),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () => _showToast(
                                'Fotografía histórica activa: cambios no alteran tickets pagados.',
                              ),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: AppColors.surfacePure,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.borderWarm,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.history_rounded,
                                  size: 18,
                                  color: AppColors.brandDarkSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 2. Título y Subtítulo
                        const Text(
                          'Gestión de Listas de Precios',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandDarkSurface,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Control de listas vigentes, clonación y tarifas de compra exactas a 2 decimales.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.brandMuted,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 3. Hero Card: Lista Activa Predeterminada (#141E38)
                        if (defaultList != null) ...[
                          _buildDefaultHeroCard(defaultList),
                          const SizedBox(height: 14),
                        ],

                        // 4. Primary Action: Crear Nueva Lista de Precios CTA
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandYellow,
                              foregroundColor: AppColors.brandDarkSurface,
                              elevation: 2,
                              shadowColor:
                                  AppColors.brandYellow.withValues(alpha: 0.40),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => _openStep1Modal(context),
                            icon: const Icon(
                              Icons.add_circle_rounded,
                              size: 20,
                            ),
                            label: const Text(
                              'Crear Nueva Lista de Precios',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 5. Search Bar & Filter Pills
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfacePure,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.borderWarm),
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
                              hintText: 'Buscar lista por nombre o folio...',
                              hintStyle: const TextStyle(
                                fontSize: 13,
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
                        const SizedBox(height: 10),

                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterPill(
                                id: 'all',
                                label: 'Todas',
                                count: _lists.length,
                              ),
                              const SizedBox(width: 8),
                              _buildFilterPill(
                                id: 'active',
                                label: 'Vigentes',
                                count: activeLists.length,
                              ),
                              const SizedBox(width: 8),
                              _buildFilterPill(
                                id: 'archived',
                                label: 'Archivadas',
                                count: archivedLists.length,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 6. Sección: Tarifarios Registrados
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text(
                              'Tarifarios Registrados',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brandDarkSurface,
                              ),
                            ),
                            Text(
                              'Prioridad en compras',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.brandMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        if (filteredLists.isEmpty)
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
                                'No hay listas que coincidan con el filtro.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.brandMuted,
                                ),
                              ),
                            ),
                          )
                        else
                          ...filteredLists.map((list) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: PriceListCard(
                                folio: list.folio,
                                name: list.name,
                                description: list.description,
                                clonedFromFolio: list.clonedFromFolio,
                                itemsCount: list.pricesPerKgCents.length,
                                copperPriceCents:
                                    _copperReferenceCents(list.pricesPerKgCents),
                                isDefault: list.isDefault,
                                isActive: list.isActive,
                                onViewMaterials: () =>
                                    _openViewMaterialsSheet(context, list),
                                onEditPrices: () =>
                                    _openStep1Modal(context, existing: list),
                                onDuplicate: () => _clonePriceList(list),
                                onSetDefault: list.isActive && !list.isDefault
                                    ? () => _setAsDefault(list)
                                    : null,
                                onArchiveToggle: !list.isDefault
                                    ? () => _toggleArchive(list)
                                    : null,
                              ),
                            );
                          }),

                        const SizedBox(height: 4),

                        // 7. Banner Informativo: Políticas de Tarificación Segura
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.brandYellowLight
                                .withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color:
                                  AppColors.brandYellow.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: const BoxDecoration(
                                  color: AppColors.brandYellow,
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.lightbulb_rounded,
                                    size: 18,
                                    color: AppColors.brandDarkSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Políticas de Tarificación Segura',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.brandDarkSurface,
                                      ),
                                    ),
                                    SizedBox(height: 3),
                                    Text(
                                      'La lista marcada como Principal / Default se propone automáticamente en nuevas compras (caja única, sin redondeo). Los cambios posteriores no alteran tickets ya pagados.',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: Color(0xFF604100),
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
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

      // ── Cápsula Inferior Flotante Obligatoria (solo cuando se abre con push)
      bottomNavigationBar: widget.isRootTab
          ? null
          : FloatingAmberBottomNav(
              currentIndex: 2,
              onTabSelected: (index) {
                Navigator.of(context).popUntil((route) => route.isFirst);
                widget.onNavigateTab?.call(index);
              },
              onAddPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => NewPurchaseScreen(
                      onNavigateTab: widget.onNavigateTab,
                    ),
                  ),
                );
              },
            ),
    );
  }

  // ── Hero Card de Lista Activa Predeterminada (#141E38) ─────────────────────
  Widget _buildDefaultHeroCard(_PriceListRecord list) {
    final copperCents = _copperReferenceCents(list.pricesPerKgCents) ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.brandDarkSurface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [AppShadows.cardDark],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -36,
            top: -36,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: AppColors.brandYellow.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -30,
            bottom: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top badges
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF49D867).withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Color(0xFF53E16F),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Flexible(
                              child: Text(
                                'ACTIVA / DEFAULT EN SISTEMA',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF72FE88),
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '#${list.folio}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFE2E8F0),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Title & Local Operation subtitle
                Text(
                  list.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 4),
                const Row(
                  children: [
                    Icon(
                      Icons.storefront_rounded,
                      size: 15,
                      color: AppColors.brandYellow,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Operación Local • Caja Única',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFFCBD5E1),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Quick Metrics Ribbon (3 cols)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Materiales',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFFCBD5E1),
                              ),
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${list.pricesPerKgCents.length} ítems',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Cobre 1ra (Ref)',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFFCBD5E1),
                              ),
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${NumberFormatter.formatCurrency(copperCents / 100.0)}/kg',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandYellow,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Redondeo',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFFCBD5E1),
                              ),
                            ),
                            SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Exacto 2d',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF72FE88),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Footer metadata & Editar Precios CTA
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 13,
                                color: Color(0xFF94A3B8),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'Act: ${DateFormatter.formatDate(list.updatedAt)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: Color(0xFFCBD5E1),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${DateFormatter.formatTime12h(list.updatedAt)} • Sin redondeo',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandYellow,
                        foregroundColor: AppColors.brandDarkSurface,
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => _openStep1Modal(context, existing: list),
                      icon: const Icon(Icons.edit_rounded, size: 17),
                      label: const Text(
                        'Editar Precios',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPill({
    required String id,
    required String label,
    required int count,
  }) {
    final selected = _selectedFilter == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandDarkSurface : AppColors.surfacePure,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.brandDarkSurface : AppColors.borderWarm,
          ),
          boxShadow: selected ? const [AppShadows.soft] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected ? Colors.white : AppColors.brandDarkSurface,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.20)
                    : AppColors.scaffoldBackground,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.brandMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Establecer como Principal / Default (única lista activa default) ───────
  Future<void> _setAsDefault(_PriceListRecord target) async {
    final now = DateTime.now();
    final updated = _lists.map((l) {
      return l.copyWith(
        isDefault: l.id == target.id,
        isActive: l.id == target.id ? true : l.isActive,
        updatedAt: l.id == target.id ? now : l.updatedAt,
      );
    }).toList();

    await _persistPriceLists(
      updated,
      changeSummary: 'Último cambio: ${target.folio} establecida como predeterminada',
    );
    _showToast('${target.name} es ahora la lista predeterminada.');
  }

  // ── Clonar Lista Existente (independiente) ─────────────────────────────────
  Future<void> _clonePriceList(_PriceListRecord source) async {
    final now = DateTime.now();
    final newFolio = _nextFolio();
    final cloned = _PriceListRecord(
      id: UuidGenerator.v4(),
      folio: newFolio,
      name: '${source.name} (Copia)',
      description: 'Clonada de ${source.folio} • Independiente',
      clonedFromFolio: source.folio,
      isDefault: false,
      isActive: true,
      pricesPerKgCents: Map<String, int>.from(source.pricesPerKgCents),
      createdAt: now,
      updatedAt: now,
    );

    await _persistPriceLists(
      [..._lists, cloned],
      changeSummary: 'Último cambio: Lista $newFolio clonada de ${source.folio}',
    );
    _showToast('Lista clonada: $newFolio');
  }

  // ── Archivar / Reactivar (borrado lógico) ──────────────────────────────────
  Future<void> _toggleArchive(_PriceListRecord target) async {
    if (target.isDefault) {
      _showToast(
        'No puedes archivar la lista predeterminada. Selecciona otra primero.',
        isError: true,
      );
      return;
    }

    final now = DateTime.now();
    final nextActive = !target.isActive;
    final updated = _lists.map((l) {
      if (l.id != target.id) return l;
      return l.copyWith(isActive: nextActive, updatedAt: now);
    }).toList();

    await _persistPriceLists(
      updated,
      changeSummary: nextActive
          ? 'Último cambio: Lista ${target.folio} reactivada'
          : 'Último cambio: Lista ${target.folio} archivada',
    );
    _showToast(
      nextActive
          ? 'Lista ${target.folio} reactivada.'
          : 'Lista ${target.folio} archivada (historial conservado).',
    );
  }

  // ── Modal Paso 1 de 3: Crear / Configurar Lista de Precios ────────────────
  void _openStep1Modal(BuildContext context, {_PriceListRecord? existing}) {
    final isEdit = existing != null;
    final sources = _lists
        .where((l) => l.isActive)
        .map(
          (l) => PriceListSourceOption(
            id: l.id,
            folio: l.folio,
            name: l.name,
            isDefault: l.isDefault,
            pricesPerKgCents: l.pricesPerKgCents,
          ),
        )
        .toList();

    final mergedExistingPrices =
        isEdit ? _mergedPricesWithCatalogDefaults(existing.pricesPerKgCents) : null;
    final defaultBasePrices =
        Map<String, int>.from(_defaultPurchasePricesByMaterialId);

    PriceListStep1Modal.show(
      context,
      isEdit: isEdit,
      initialFolio: existing?.folio ?? _nextFolio(),
      initialName: existing?.name ?? '',
      initialDescription: existing?.description ?? '',
      initialIsDefault: existing?.isDefault ?? false,
      existingPricesCents: mergedExistingPrices,
      defaultBasePricesCents: defaultBasePrices,
      previewReferenceCents: _copperReferenceCents(
            mergedExistingPrices ?? defaultBasePrices,
          ) ??
          0,
      availableSources: sources,
      onComplete: (result) async {
        final now = DateTime.now();
        late _PriceListRecord savedList;
        List<_PriceListRecord> updated;

        if (isEdit) {
          savedList = existing.copyWith(
            name: result.name,
            description: result.description,
            isDefault: result.setAsDefault ? true : existing.isDefault,
            isActive: result.saveAsDraft ? false : true,
            updatedAt: now,
          );
          updated = _lists.map((l) {
            if (l.id == existing.id) return savedList;
            if (result.setAsDefault) return l.copyWith(isDefault: false);
            return l;
          }).toList();
        } else {
          savedList = _PriceListRecord(
            id: UuidGenerator.v4(),
            folio: result.folio,
            name: result.name,
            description: result.description,
            clonedFromFolio: result.clonedFromFolio,
            isDefault: result.setAsDefault,
            isActive: !result.saveAsDraft,
            pricesPerKgCents: result.initialPricesPerKgCents,
            createdAt: now,
            updatedAt: now,
          );
          final base = result.setAsDefault
              ? _lists.map((l) => l.copyWith(isDefault: false)).toList()
              : List<_PriceListRecord>.from(_lists);
          updated = [...base, savedList];
        }

        await _persistPriceLists(
          updated,
          changeSummary: isEdit
              ? 'Último cambio: Lista ${savedList.folio} actualizada'
              : 'Último cambio: Lista ${savedList.folio} creada',
        );

        _showToast(
          result.saveAsDraft
              ? 'Borrador guardado: ${savedList.folio}'
              : (isEdit
                  ? 'Configuración guardada: ${savedList.folio}'
                  : 'Lista creada: ${savedList.folio}'),
        );

        if (result.continueToPriceEditor && mounted) {
          // Paso 2 de 3: abrir modal de calibración de precios por kg
          final baseSource = result.clonedFromFolio != null
              ? _lists
                  .where((l) => l.folio == result.clonedFromFolio)
                  .firstOrNull
              : existing;
          final basePrices = _mergedPricesWithCatalogDefaults(
            baseSource?.pricesPerKgCents,
          );
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _openStep2Modal(
                this.context,
                savedList,
                basePricesCents: basePrices,
              );
            }
          });
        }
      },
    );
  }

  Future<void> _persistSalePrices(Map<String, int> salePricesByKey) async {
    if (salePricesByKey.isEmpty) return;
    final db = ref.read(databaseProvider);
    final nowIso = DateTime.now().toIso8601String();
    await db.transaction(() async {
      for (final entry in salePricesByKey.entries) {
        final uuid = entry.key;
        if (!UuidGenerator.isValid(uuid)) continue;
        await (db.update(db.catalogMaterials)..where((t) => t.id.equals(uuid)))
            .write(
          CatalogMaterialsCompanion(
            salePricePerKgCents: Value(entry.value),
            updatedAt: Value(nowIso),
          ),
        );
        _salePricesByMaterialId[uuid] = entry.value;
      }
    });
  }

  // ── Modal Paso 2 de 3: Calibración de Precios (`rounding = none`) ─────────
  void _openStep2Modal(
    BuildContext context,
    _PriceListRecord list, {
    required Map<String, int> basePricesCents,
  }) {
    PriceListStep2Modal.show(
      context,
      folio: list.folio,
      listName: list.name,
      materials: _buildCalibrationMaterials(),
      basePricesCents: basePricesCents,
      initialPricesCents: _mergedPricesWithCatalogDefaults(list.pricesPerKgCents),
      initialSalePricesCents: Map<String, int>.from(_salePricesByMaterialId),
      onComplete: (step2Result) async {
        await _persistSalePrices(step2Result.calibratedSalePricesCents);
        final now = DateTime.now();
        final isDraft = step2Result.action == PriceListStep2Action.saveDraft;
        final updatedList = list.copyWith(
          pricesPerKgCents: step2Result.calibratedPricesCents,
          isActive: isDraft && !list.isDefault ? false : list.isActive,
          updatedAt: now,
        );

        final updated = _lists.map((l) {
          if (l.id != list.id) return l;
          return updatedList;
        }).toList();

        await _persistPriceLists(
          updated,
          changeSummary: isDraft
              ? 'Último cambio: Borrador guardado en ${list.folio}'
              : 'Último cambio: Precios calibrados en ${list.folio}',
        );

        if (step2Result.action == PriceListStep2Action.backToStep1 && mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _openStep1Modal(this.context, existing: updatedList);
            }
          });
          return;
        }

        if (step2Result.action == PriceListStep2Action.continueToStep3 &&
            mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _openStep3Modal(
                this.context,
                updatedList,
                basePricesCents: basePricesCents,
              );
            }
          });
          return;
        }

        _showToast(
          isDraft
              ? 'Borrador guardado: ${list.folio}'
              : 'Precios calibrados en ${list.folio}',
        );
      },
    );
  }

  // ── Modal Paso 3 de 3: Revisión Final y Publicación Local ─────────────────
  void _openStep3Modal(
    BuildContext context,
    _PriceListRecord list, {
    required Map<String, int> basePricesCents,
  }) {
    PriceListStep3Modal.show(
      context,
      folio: list.folio,
      listName: list.name,
      description: list.description,
      initialSetAsDefault: list.isDefault,
      materials: _buildReviewMaterials(),
      basePricesCents: basePricesCents,
      calibratedPricesCents: list.pricesPerKgCents,
      calibratedSalePricesCents: Map<String, int>.from(_salePricesByMaterialId),
      onComplete: (step3Result) async {
        await _persistSalePrices(step3Result.calibratedSalePricesCents);
        if (step3Result.action == PriceListStep3Action.backToStep2 && mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _openStep2Modal(
                this.context,
                list,
                basePricesCents: basePricesCents,
              );
            }
          });
          return;
        }

        final now = DateTime.now();
        final isDraft = step3Result.action == PriceListStep3Action.saveDraft;
        final makeDefault = !isDraft && step3Result.setAsDefault;

        final updated = _lists.map((l) {
          if (l.id == list.id) {
            return l.copyWith(
              isActive: isDraft && !l.isDefault ? false : true,
              isDefault: makeDefault ? true : l.isDefault,
              updatedAt: now,
            );
          }
          if (makeDefault) {
            return l.copyWith(isDefault: false);
          }
          return l;
        }).toList();

        await _persistPriceLists(
          updated,
          changeSummary: isDraft
              ? 'Último cambio: Lista ${list.folio} guardada como borrador'
              : (makeDefault
                  ? 'Último cambio: ${list.folio} publicada como predeterminada'
                  : 'Último cambio: Lista ${list.folio} publicada'),
        );

        if (isDraft) {
          _showToast('Borrador guardado: ${list.folio}');
          return;
        }

        final publishedList =
            updated.where((l) => l.id == list.id).firstOrNull ?? list;

        if (mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            PriceListPublishedModal.show(
              this.context,
              folio: publishedList.folio,
              listName: publishedList.name,
              itemsCount: publishedList.pricesPerKgCents.length,
              isDefault: publishedList.isDefault,
              publishedAt: now,
              onAction: (action) {
                switch (action) {
                  case PriceListPublishedAction.viewCatalog:
                    _showToast(
                      'Lista ${publishedList.folio} activa en el catálogo.',
                    );
                    break;
                  case PriceListPublishedAction.viewPrices:
                    _openViewMaterialsSheet(this.context, publishedList);
                    break;
                  case PriceListPublishedAction.newPurchase:
                    Navigator.of(this.context).push(
                      MaterialPageRoute(
                        builder: (_) => const NewPurchaseScreen(),
                      ),
                    );
                    break;
                  case PriceListPublishedAction.backToHome:
                    Navigator.of(this.context)
                        .popUntil((route) => route.isFirst);
                    widget.onNavigateTab?.call(0);
                    break;
                }
              },
            );
          });
        }
      },
    );
  }

  // ── Hoja: Ver Materiales y Tarifas de una Lista ────────────────────────────
  void _openViewMaterialsSheet(BuildContext context, _PriceListRecord list) {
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
                '${list.folio} • ${list.name}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandDarkSurface,
                ),
              ),
              const SizedBox(height: 12),
              if (_catalogMaterials.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'No hay materiales activos registrados en el catálogo.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.brandMuted),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.55,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: _catalogMaterials.map((mat) {
                        final cents = list.pricesPerKgCents[mat.id] ?? 0;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.scaffoldBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.borderWarm),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  mat.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.brandDarkSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${NumberFormatter.formatCurrency(cents / 100.0)} / kg',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandYellowDeep,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
