import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/floating_nav_bar.dart';
import 'features/admin/presentation/screens/admin_screen.dart';
import 'features/admin/presentation/screens/price_lists_screen.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'features/purchases/presentation/screens/new_purchase_screen.dart';
import 'features/reports/presentation/screens/reports_screen.dart';

class MatApp extends StatefulWidget {
  const MatApp({super.key});

  @override
  State<MatApp> createState() => _MatAppState();
}

class _MatAppState extends State<MatApp> {
  int _currentIndex = 0;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    // 0: Inicio (DashboardScreen)
    // 1: Admin (AdminScreen - Panel Administrativo)
    // 2: Precios (PriceListsScreen - Gestión de Listas de Precios)
    // 3: Balance / Métricas (ReportsScreen)
    final screens = [
      DashboardScreen(
        onNavigateTab: (index) => setState(() => _currentIndex = index),
      ),
      AdminScreen(
        onNavigateTab: (index) => setState(() => _currentIndex = index),
      ),
      PriceListsScreen(
        isRootTab: true,
        onNavigateTab: (index) => setState(() => _currentIndex = index),
      ),
      const ReportsScreen(),
    ];

    return MaterialApp(
      title: 'MatApp',
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.kineticAmber,
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: mediaQuery.textScaler.clamp(
              minScaleFactor: 1.0,
              maxScaleFactor: 1.25,
            ),
          ),
          child: child!,
        );
      },
      home: Builder(
        builder: (homeContext) {
          return Scaffold(
            extendBody: true,
            body: IndexedStack(
              index: _currentIndex,
              children: screens,
            ),
            bottomNavigationBar: FloatingAmberBottomNav(
              currentIndex: _currentIndex,
              onTabSelected: (index) => setState(() => _currentIndex = index),
              onAddPressed: () {
                _navigatorKey.currentState?.push(
                  MaterialPageRoute(
                    builder: (_) => NewPurchaseScreen(
                      onNavigateTab: (index) =>
                          setState(() => _currentIndex = index),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
