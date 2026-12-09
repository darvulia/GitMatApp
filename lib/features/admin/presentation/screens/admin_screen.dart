import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/material_types.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../database/app_database.dart';
import '../../../dashboard/presentation/widgets/operator_header.dart';
import '../../../purchases/domain/entities/purchase_item.dart';
import '../../../purchases/presentation/providers/purchases_provider.dart';
import '../../../reports/presentation/screens/reports_screen.dart';
import '../../../waste/presentation/screens/waste_list_screen.dart';
import '../widgets/admin_hero_banner.dart';
import '../widgets/admin_module_tile.dart';
import 'catalogs_screen.dart';
import 'delivery_cutoffs_screen.dart';
import 'finance_control_screen.dart';
import 'price_lists_screen.dart';

/// Stream reactivo del catálogo de materiales almacenado en SQLite (`materialsTable`)
final adminMaterialsStreamProvider = StreamProvider.autoDispose<List<MaterialsTableData>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.materialsTable).watch();
});

class AdminScreen extends ConsumerStatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const AdminScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  static const int _defaultOpeningBalanceCents = 5000000; // $50,000.00 MXN caja única
  static const String _priceListsStorageKey = 'mvp_catalog_price_lists_v1';

  String? _activeToastMessage;
  Timer? _toastTimer;
  DateTime? _lastManualBackupAt;
  String? _lastManualBackupPath;
  int _priceListsCount = 2;

  @override
  void initState() {
    super.initState();
    _loadPriceListsCount();
  }

  Future<void> _loadPriceListsCount() async {
    final prefs = await SharedPreferences.getInstance();
    final listsJson = prefs.getString(_priceListsStorageKey);
    if (listsJson != null && listsJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(listsJson) as List<dynamic>;
        if (mounted) {
          setState(() => _priceListsCount = decoded.length);
        }
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  void _triggerModuleToast(String moduleName) {
    _toastTimer?.cancel();
    setState(() {
      _activeToastMessage = 'Abriendo módulo de $moduleName...';
    });
    _toastTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) {
        setState(() => _activeToastMessage = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final purchasesAsync = ref.watch(purchasesListStreamProvider);
    final materialsAsync = ref.watch(adminMaterialsStreamProvider);

    final purchases = purchasesAsync.valueOrNull ?? const <PurchaseItem>[];
    final materials = materialsAsync.valueOrNull ?? const <MaterialsTableData>[];
    final activeMaterials = materials.where((m) => m.isActive).toList();

    final hasPurchases = purchases.isNotEmpty;

    // Cálculos exactos en centavos y gramos (regla `rounding = none`)
    final int totalOutflowsCents = purchases.fold<int>(
      0,
      (sum, item) => sum + (item.totalCost * 100).round(),
    );
    final int availableCashCents = hasPurchases
        ? (_defaultOpeningBalanceCents - totalOutflowsCents)
        : 3285000; // $32,850.00 MXN

    final int totalNetGrams = purchases.fold<int>(
      0,
      (sum, item) => sum + (item.netQuantity * 1000).round(),
    );
    final int totalWasteGrams = purchases.fold<int>(
      0,
      (sum, item) => sum + (item.wasteQuantity * 1000).round(),
    );
    final int grossGrams = totalNetGrams + totalWasteGrams;
    final double avgWastePct = hasPurchases && grossGrams > 0
        ? (totalWasteGrams / grossGrams) * 100.0
        : 2.8;

    final int materialTypesCount = activeMaterials.isNotEmpty ? activeMaterials.length : 4;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground, // #FBF9F5 exacto del HTML
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── TopBar Fija Homologada (Alex Harrison PRO) ───────────────────
            OperatorHeader(
              operatorName: 'Alex Harrison',
              operatorRole: 'Comprador • Caja Principal',
              onNotificationTap: () => _openCashCutModal(
                context,
                openingCents: _defaultOpeningBalanceCents,
                outflowsCents: hasPurchases ? totalOutflowsCents : 1715000,
                expectedCents: availableCashCents,
              ),
            ),

            // ── Contenido Administrativo Desplazable ─────────────────────────
            Expanded(
              child: RefreshIndicator(
                color: AppColors.brandDarkSurface,
                backgroundColor: AppColors.brandYellow,
                onRefresh: () async {
                  ref.invalidate(purchasesListStreamProvider);
                  ref.invalidate(adminMaterialsStreamProvider);
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 124),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. HERO BANNER: Módulo de Administración (Caja Única & Lote Activo)
                      AdminHeroBanner(
                        balanceCents: availableCashCents,
                        statusPillText: 'TURNO ACTIVO',
                        activeCutoffCode: 'ENT-085',
                        onCutoffTap: () {
                          _triggerModuleToast('Cortes de Entrega');
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => DeliveryCutoffsScreen(
                                onNavigateTab: widget.onNavigateTab,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // 2. ENCABEZADO DE SECCIÓN: Panel Administrativo (7 Módulos MVP)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Panel Administrativo',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandDarkSurface,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Gestión y catálogos operativos',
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
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.brandYellow.withValues(alpha: 0.20),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.brandYellow.withValues(alpha: 0.40),
                                  width: 1,
                                ),
                              ),
                              child: const Text(
                                '7 Módulos',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.brandDarkSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 3. GRID DE MÓDULOS ADMINISTRATIVOS (2 Columnas)
                      // ── Fila 1: Catálogos (materials / classifications) + Cortes Entrega (delivery_cutoffs)
                      Row(
                        children: [
                          Expanded(
                            child: AdminModuleTile(
                              icon: Icons.category_rounded,
                              iconBg: const Color(0xFFFFF4DE),
                              iconColor: AppColors.brandYellowDeep,
                              iconBorderColor: AppColors.brandYellow.withValues(alpha: 0.30),
                              badgeText: '$materialTypesCount Tipos',
                              badgeBg: const Color(0xFFFFF4DE),
                              badgeTextColor: AppColors.brandYellowDeep,
                              badgeBorderColor: AppColors.brandYellow.withValues(alpha: 0.25),
                              title: 'Catálogos',
                              subtitle: 'Materiales, vendedores y compradores',
                              actionLabel: 'Configurar',
                              onTap: () {
                                _triggerModuleToast('Catálogos');
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => CatalogsScreen(
                                      onNavigateTab: widget.onNavigateTab,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AdminModuleTile(
                              icon: Icons.local_shipping_rounded,
                              iconBg: AppColors.brandDarkSurface,
                              iconColor: AppColors.brandYellow,
                              badgeText: 'ENT-085',
                              badgeBg: const Color(0xFFF1F5F9),
                              badgeTextColor: AppColors.brandDarkSurface,
                              badgeBorderColor: const Color(0xFFE2E8F0),
                              title: 'Cortes Entrega',
                              subtitle: 'Paquetes limpios a fundición sin QR',
                              actionLabel: 'Ver Lotes',
                              onTap: () {
                                _triggerModuleToast('Cortes de Entrega');
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => DeliveryCutoffsScreen(
                                      onNavigateTab: widget.onNavigateTab,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // ── Fila 2: Control Finanzas (cash_register) + Listas de Precios (price_lists)
                      Row(
                        children: [
                          Expanded(
                            child: AdminModuleTile(
                              icon: Icons.account_balance_wallet_rounded,
                              iconBg: const Color(0xFFECFDF5), // emerald-50
                              iconColor: const Color(0xFF047857), // emerald-700
                              iconBorderColor: const Color(0xFFA7F3D0), // emerald-200
                              badgeText: '1 Caja',
                              badgeBg: const Color(0xFFD1FAE5), // emerald-100
                              badgeTextColor: const Color(0xFF065F46), // emerald-800
                              title: 'Control Finanzas',
                              subtitle: 'Caja única, ingresos, gastos y arqueo',
                              actionLabel: 'Arqueo',
                              onTap: () {
                                _triggerModuleToast('Control Financiero');
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => FinanceControlScreen(
                                      onNavigateTab: widget.onNavigateTab,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AdminModuleTile(
                              icon: Icons.sell_rounded,
                              iconBg: AppColors.brandYellowLight,
                              iconColor: AppColors.brandYellowDeep,
                              iconBorderColor: AppColors.brandYellow.withValues(alpha: 0.30),
                              badgeText: '$_priceListsCount Vigentes',
                              badgeBg: AppColors.brandYellowLight,
                              badgeTextColor: AppColors.brandYellowDeep,
                              badgeBorderColor: AppColors.brandYellow.withValues(alpha: 0.25),
                              title: 'Listas de Precios',
                              subtitle: 'Tarifas por kilo, clonación y lista activa',
                              actionLabel: 'Gestionar',
                              onTap: () async {
                                _triggerModuleToast('Listas de Precios');
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => PriceListsScreen(
                                      onNavigateTab: widget.onNavigateTab,
                                    ),
                                  ),
                                );
                                if (mounted) {
                                  await _loadPriceListsCount();
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // ── Fila 3: Inventario & Mermas (inventory_movements) + Respaldo Manual (backup_history)
                      Row(
                        children: [
                          Expanded(
                            child: AdminModuleTile(
                              icon: Icons.scale_rounded,
                              iconBg: const Color(0xFFFFFBEB), // amber-50
                              iconColor: AppColors.brandYellowDeep,
                              iconBorderColor: AppColors.brandYellow.withValues(alpha: 0.30),
                              badgeText: '-${avgWastePct.toStringAsFixed(1)}% prom',
                              badgeBg: const Color(0xFFFEF3C7), // amber-100
                              badgeTextColor: AppColors.brandYellowDeep,
                              title: 'Mermas y Ajustes',
                              subtitle: 'Existencias, mermas y saldos negativos',
                              actionLabel: 'Inventario',
                              onTap: () {
                                _triggerModuleToast('Mermas e Inventario');
                                _openInventoryAndWasteSheet(context, purchases);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AdminModuleTile(
                              icon: Icons.save_alt_rounded,
                              iconBg: const Color(0xFFFFF4DE),
                              iconColor: AppColors.brandYellowDeep,
                              iconBorderColor: AppColors.brandYellow.withValues(alpha: 0.30),
                              badgeText: 'Manual',
                              badgeBg: const Color(0xFFFFF4DE),
                              badgeTextColor: AppColors.brandYellowDeep,
                              badgeBorderColor: AppColors.brandYellow.withValues(alpha: 0.25),
                              title: 'Respaldo Local',
                              subtitle: 'Exportar y restaurar base SQLite local',
                              actionLabel: 'Respaldar',
                              onTap: () {
                                _triggerModuleToast('Respaldo Manual');
                                _openManualBackupSheet(context);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // ── Fila 4 (Ancho Completo col-span-2): Reportes & Métricas ──
                      AdminWideModuleTile(
                        icon: Icons.bar_chart_rounded,
                        iconBg: const Color(0xFFEEF2FF), // indigo-50
                        iconColor: AppColors.brandDark,
                        iconBorderColor: const Color(0xFFC7D2FE), // indigo-200
                        title: 'Reportes & Métricas',
                        badgeText: '${purchases.length} Tickets',
                        badgeBg: const Color(0xFFE0E7FF), // indigo-100
                        badgeTextColor: AppColors.brandDark,
                        subtitle: 'Compras por periodo, vendedor, material y cortes de caja',
                        actionLabel: 'Generar',
                        onTap: () {
                          _triggerModuleToast('Reportes & Métricas');
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ReportsScreen()),
                          );
                        },
                      ),
                      const SizedBox(height: 14),

                      // 4. TARJETA DE ACCIÓN RÁPIDA: Corte Manual Diario & Arqueo (Caja Única MVP)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8ED),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.brandYellow.withValues(alpha: 0.50),
                            width: 1,
                          ),
                          boxShadow: const [AppShadows.soft],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.brandYellow,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.point_of_sale_rounded,
                                  color: AppColors.brandDarkSurface,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Corte de Caja & Arqueo Diario',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandDarkSurface,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Balance de caja única listo para cierre manual',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.brandMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: () => _openCashCutModal(
                                context,
                                openingCents: _defaultOpeningBalanceCents,
                                outflowsCents: hasPurchases ? totalOutflowsCents : 1715000,
                                expectedCents: availableCashCents,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.brandDarkSurface,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'Cerrar',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 5. TOAST DE ACCIÓN INTERACTIVO (idéntico a #moduleToast del HTML)
                      if (_activeToastMessage != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                          decoration: BoxDecoration(
                            color: AppColors.brandDarkSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF334155)),
                            boxShadow: const [AppShadows.cardDark],
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.brandYellow,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _activeToastMessage!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'LISTO',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandYellow,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 3. Hoja de Inventario, Existencias (incl. negativos) y Mermas ──────────
  void _openInventoryAndWasteSheet(BuildContext context, List<PurchaseItem> purchases) {
    final stockGramsByMetal = <MetalType, int>{
      for (final m in MetalType.values) m: 0,
    };
    for (final p in purchases) {
      stockGramsByMetal[p.materialType] =
          (stockGramsByMetal[p.materialType] ?? 0) + (p.netQuantity * 1000).round();
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfacePure,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSheetHandle(),
              const SizedBox(height: 14),
              const Text(
                'Existencias de Inventario y Mermas',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandDarkSurface,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Política warning activa: advierte ante salidas superiores y permite existencias negativas visibles.',
                style: TextStyle(fontSize: 12, color: AppColors.brandMuted),
              ),
              const SizedBox(height: 12),
              ...MetalType.values.map((metal) {
                final grams = stockGramsByMetal[metal] ?? 0;
                final isNegative = grams < 0;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        metal.displayName,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandDarkSurface,
                        ),
                      ),
                      Text(
                        '${NumberFormatter.formatNumber(grams / 1000.0)} kg',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: isNegative ? AppColors.error : AppColors.brandDarkSurface,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandDarkSurface,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const WasteListScreen()),
                    );
                  },
                  icon: const Icon(Icons.scale_outlined, color: AppColors.brandYellow, size: 18),
                  label: const Text(
                    'VER AUDITORÍA DE MERMAS',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.6),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── 5. Hoja de Respaldo Manual Local SQLite (`manual` — Regla 6.5 MVP) ─────
  void _openManualBackupSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfacePure,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSheetHandle(),
                  const SizedBox(height: 14),
                  const Text(
                    'Respaldo y Restauración Manual (100% Local)',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandDarkSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Sin respaldos automáticos ni subida a la nube. Conserva una copia local segura de la base SQLite.',
                    style: TextStyle(fontSize: 12, color: AppColors.brandMuted),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWarm,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderWarm),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ÚLTIMO RESPALDO MANUAL EXITOSO',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandMuted,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _lastManualBackupAt != null
                              ? '${DateFormatter.formatDate(_lastManualBackupAt!)} • ${DateFormatter.formatTime12h(_lastManualBackupAt!)}'
                              : 'Aún no se ha generado un respaldo en esta sesión',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandDarkSurface,
                          ),
                        ),
                        if (_lastManualBackupPath != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            _lastManualBackupPath!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10.5, color: AppColors.brandMuted),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandDarkSurface,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () async {
                        final docsDir = await getApplicationDocumentsDirectory();
                        final sourceDb = File(p.join(docsDir.path, AppConstants.dbName));
                        final backupsDir = Directory(p.join(docsDir.path, 'backups'));
                        if (!backupsDir.existsSync()) {
                          await backupsDir.create(recursive: true);
                        }
                        final now = DateTime.now();
                        final stamp =
                            '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
                        final targetPath = p.join(backupsDir.path, 'matapp_backup_$stamp.sqlite');

                        if (sourceDb.existsSync()) {
                          await sourceDb.copy(targetPath);
                        }
                        if (!mounted) return;
                        setState(() {
                          _lastManualBackupAt = now;
                          _lastManualBackupPath = targetPath;
                        });
                        setSheetState(() {});
                      },
                      icon: const Icon(Icons.save_alt_rounded, color: AppColors.brandYellow, size: 18),
                      label: const Text(
                        'CREAR RESPALDO MANUAL AHORA',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.6),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ── 6. Modal de Corte de Caja Única & Arqueo Manual (`CAJ-YYYYMMDD-####`) ──
  void _openCashCutModal(
    BuildContext context, {
    required int openingCents,
    required int outflowsCents,
    required int expectedCents,
  }) {
    final countedController = TextEditingController(
      text: (expectedCents / 100.0).toStringAsFixed(2),
    );
    final now = DateTime.now();
    final folio =
        'CAJ-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-0001';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfacePure,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final parsed = double.tryParse(countedController.text.replaceAll(',', '')) ?? 0.0;
            final countedCents = (parsed * 100).round();
            final differenceCents = countedCents - expectedCents;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 28,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSheetHandle(),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Corte Manual de Caja Única',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandDarkSurface,
                          ),
                        ),
                      ),
                      Text(
                        folio,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandYellowDeep,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Importes exactos a 2 decimales sin redondeo comercial.',
                    style: TextStyle(fontSize: 12, color: AppColors.brandMuted),
                  ),
                  const SizedBox(height: 14),
                  _buildInfoLine(
                    'Saldo Inicial',
                    NumberFormatter.formatCurrency(openingCents / 100.0),
                  ),
                  _buildInfoLine(
                    'Compras Pagadas (Egresos)',
                    '-${NumberFormatter.formatCurrency(outflowsCents / 100.0)}',
                    valueColor: AppColors.warning,
                  ),
                  const Divider(height: 18),
                  _buildInfoLine(
                    'Saldo Esperado',
                    NumberFormatter.formatCurrency(expectedCents / 100.0),
                    isBold: true,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWarm,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderAmberInput),
                    ),
                    child: TextField(
                      controller: countedController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setModalState(() {}),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandDarkSurface,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        labelText: 'EFECTIVO CONTADO EN CAJA (MXN)',
                        labelStyle: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandMuted,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildInfoLine(
                    'Diferencia de Arqueo',
                    '${differenceCents >= 0 ? '+' : '-'}${NumberFormatter.formatCurrency(differenceCents.abs() / 100.0)}',
                    isBold: true,
                    valueColor: differenceCents == 0
                        ? AppColors.success
                        : (differenceCents > 0 ? AppColors.info : AppColors.error),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandDarkSurface,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        _triggerModuleToast('Corte $folio registrado');
                      },
                      child: const Text(
                        'CONFIRMAR CORTE DIARIO',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.6),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSheetHandle() {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.divider,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildInfoLine(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isBold ? 13.5 : 12.5,
                fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
                color: isBold ? AppColors.brandDarkSurface : AppColors.brandMuted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: isBold ? 14.5 : 12.5,
                fontWeight: FontWeight.w800,
                color: valueColor ?? AppColors.brandDarkSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
