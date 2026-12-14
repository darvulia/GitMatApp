import 'package:flutter/material.dart';

import '../features/backup/presentation/screens/local_backup_screen.dart';
import '../features/cash/presentation/screens/finance_control_screen.dart';
import '../features/catalogs/buyers/presentation/screens/buyers_catalog_screen.dart';
import '../features/catalogs/materials/presentation/screens/materials_catalog_screen.dart';
import '../features/catalogs/presentation/screens/catalogs_screen.dart';
import '../features/catalogs/sellers/presentation/screens/sellers_catalog_screen.dart';
import '../features/delivery/presentation/screens/delivery_cutoffs_screen.dart';
import '../features/price_lists/presentation/screens/price_lists_screen.dart';
import '../features/purchases/presentation/screens/new_purchase_screen.dart';
import '../features/purchases/presentation/screens/purchases_history_screen.dart';
import '../features/reports/presentation/screens/reports_screen.dart';
import '../features/waste/presentation/screens/waste_list_screen.dart';

/// Nombres de ruta centralizados de MatApp.
class AppRoutes {
  AppRoutes._();

  static const String newPurchase = '/new-purchase';
  static const String purchasesHistory = '/purchases-history';
  static const String catalogs = '/catalogs';
  static const String catalogMaterials = '/catalogs/materials';
  static const String catalogBuyers = '/catalogs/buyers';
  static const String catalogSellers = '/catalogs/sellers';
  static const String priceLists = '/price-lists';
  static const String cash = '/cash';
  static const String delivery = '/delivery';
  static const String backup = '/backup';
  static const String reports = '/reports';
  static const String waste = '/waste';
}

/// Enrutador centralizado para navegación tipada entre módulos.
class AppRouter {
  AppRouter._();

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final onNavigateTab = settings.arguments is ValueChanged<int>
        ? settings.arguments as ValueChanged<int>
        : null;

    switch (settings.name) {
      case AppRoutes.newPurchase:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => NewPurchaseScreen(onNavigateTab: onNavigateTab),
        );
      case AppRoutes.purchasesHistory:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => PurchasesHistoryScreen(onNavigateTab: onNavigateTab),
        );
      case AppRoutes.catalogs:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => CatalogsScreen(onNavigateTab: onNavigateTab),
        );
      case AppRoutes.catalogMaterials:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => MaterialsCatalogScreen(onNavigateTab: onNavigateTab),
        );
      case AppRoutes.catalogBuyers:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BuyersCatalogScreen(onNavigateTab: onNavigateTab),
        );
      case AppRoutes.catalogSellers:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => SellersCatalogScreen(onNavigateTab: onNavigateTab),
        );
      case AppRoutes.priceLists:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => PriceListsScreen(onNavigateTab: onNavigateTab),
        );
      case AppRoutes.cash:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => FinanceControlScreen(onNavigateTab: onNavigateTab),
        );
      case AppRoutes.delivery:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => DeliveryCutoffsScreen(onNavigateTab: onNavigateTab),
        );
      case AppRoutes.backup:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => LocalBackupScreen(onNavigateTab: onNavigateTab),
        );
      case AppRoutes.reports:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ReportsScreen(),
        );
      case AppRoutes.waste:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const WasteListScreen(),
        );
      default:
        return null;
    }
  }
}
