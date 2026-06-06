import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/cubit/auth_cubit.dart';
import '../../features/auth/cubit/auth_state.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/transactions/screens/transactions_screen.dart';
import '../../features/transactions/screens/add_transaction_screen.dart';
import '../../features/budgets/screens/budget_screen.dart';
import '../../features/goals/screens/goals_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/profile/screens/analytics_screen.dart';
import '../constants/app_colors.dart';
import 'route_names.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

GoRouter appRouter(AuthCubit authCubit) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: kDashboardRoute,
    refreshListenable: GoRouterRefreshStream(authCubit.stream),
    redirect: (context, state) {
      final isAuthenticated = authCubit.state.isAuthenticated;
      final isAuthRoute = state.matchedLocation == kLoginRoute || state.matchedLocation == kRegisterRoute;

      if (!isAuthenticated && !isAuthRoute) return kLoginRoute;
      if (isAuthenticated && isAuthRoute) return kDashboardRoute;
      return null;
    },
    routes: [
      GoRoute(path: kLoginRoute, builder: (context, state) => LoginScreen()),
      GoRoute(path: kRegisterRoute, builder: (context, state) => RegisterScreen()),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => _ScaffoldWithBottomNav(child: child),
        routes: [
          GoRoute(path: kDashboardRoute, builder: (context, state) => const DashboardScreen()),
          GoRoute(path: kTransactionsRoute, builder: (context, state) => const TransactionsScreen()),
          GoRoute(path: kBudgetsRoute, builder: (context, state) => const BudgetScreen()),
          GoRoute(path: kGoalsRoute, builder: (context, state) => const GoalsScreen()),
          GoRoute(path: kProfileRoute, builder: (context, state) => const ProfileScreen()),
        ],
      ),
      GoRoute(path: kAddTransactionRoute, parentNavigatorKey: _rootNavigatorKey, builder: (context, state) => const AddTransactionScreen()),
      GoRoute(path: kAnalyticsRoute, parentNavigatorKey: _rootNavigatorKey, builder: (context, state) => const AnalyticsScreen()),
    ],
  );
}

class _ScaffoldWithBottomNav extends StatelessWidget {
  final Widget child;
  const _ScaffoldWithBottomNav({required this.child});

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location == kDashboardRoute) return 0;
    if (location == kTransactionsRoute) return 1;
    if (location == kBudgetsRoute) return 2;
    if (location == kGoalsRoute) return 3;
    if (location == kProfileRoute) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final idx = _currentIndex(context);
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.surfaceLight.withOpacity(0.3))),
        ),
        child: BottomNavigationBar(
          currentIndex: idx,
          onTap: (i) {
            switch (i) {
              case 0: context.go(kDashboardRoute); break;
              case 1: context.go(kTransactionsRoute); break;
              case 2: context.go(kBudgetsRoute); break;
              case 3: context.go(kGoalsRoute); break;
              case 4: context.go(kProfileRoute); break;
            }
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textMuted,
          selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.swap_horiz_outlined), activeIcon: Icon(Icons.swap_horiz), label: 'Transactions'),
            BottomNavigationBarItem(icon: Icon(Icons.pie_chart_outline), activeIcon: Icon(Icons.pie_chart), label: 'Budgets'),
            BottomNavigationBarItem(icon: Icon(Icons.flag_outlined), activeIcon: Icon(Icons.flag), label: 'Goals'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

/// Converts a Stream into a Listenable for GoRouter refresh
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream stream) {
    notifyListeners();
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final dynamic _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
