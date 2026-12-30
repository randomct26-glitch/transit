import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'screens/create_delivery_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/history_screen.dart';
import 'screens/route_screen.dart';
import 'screens/login_screen.dart';
import 'screens/account_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/admin_deliveries_screen.dart';
import 'screens/admin_personnel_screen.dart';
import 'screens/delivery_stops_screen.dart';
import 'screens/delivery_earnings_screen.dart';
import 'screens/delivery_map_screen.dart';
import 'services/auth_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/app_error_view.dart';

class TransitzoneApp extends StatelessWidget {
  const TransitzoneApp({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
      initialLocation: '/',
      refreshListenable: auth,
      redirect: (context, state) {
        final isLoggingIn = state.uri.path == '/login';

        if (!auth.isAuthenticated) {
          return isLoggingIn ? null : '/login';
        }

        if (isLoggingIn) {
          return auth.role == 'admin'
              ? '/admin'
              : auth.role == 'delivery'
              ? '/route'
              : '/';
        }

        if (auth.role == 'admin' &&
            !state.uri.path.startsWith('/admin') &&
            state.uri.path != '/account') {
          return '/admin';
        }

        if (auth.role == 'delivery' &&
            state.uri.path != '/route' &&
            state.uri.path != '/route/map' &&
            state.uri.path != '/route/stops' &&
            state.uri.path != '/earnings' &&
            state.uri.path != '/account') {
          return '/route';
        }

        if (auth.role == 'customer' && state.uri.path == '/admin') {
          return '/';
        }

        return null;
      },
      errorBuilder: (context, state) => AppErrorView(
        title: 'Page unavailable',
        message: 'We could not open "${state.uri.path}".',
        onRetry: () => context.go('/'),
      ),
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => LoginScreen(auth: auth),
        ),
        GoRoute(
          path: '/account',
          builder: (context, state) => AccountScreen(auth: auth),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            final destinations = switch (auth.role) {
              'admin' => const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: 'Overview',
                ),
                NavigationDestination(
                  icon: Icon(Icons.local_shipping_outlined),
                  selectedIcon: Icon(Icons.local_shipping),
                  label: 'Deliveries',
                ),
                NavigationDestination(
                  icon: Icon(Icons.map_outlined),
                  selectedIcon: Icon(Icons.map),
                  label: 'Map',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_outlined),
                  selectedIcon: Icon(Icons.people),
                  label: 'Personnel',
                ),
              ],
              'delivery' => const [
                NavigationDestination(
                  icon: Icon(Icons.route_outlined),
                  selectedIcon: Icon(Icons.route),
                  label: 'My Route',
                ),
                NavigationDestination(
                  icon: Icon(Icons.map_outlined),
                  selectedIcon: Icon(Icons.map),
                  label: 'Map',
                ),
                NavigationDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(Icons.inventory_2),
                  label: 'Stops',
                ),
                NavigationDestination(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  selectedIcon: Icon(Icons.account_balance_wallet),
                  label: 'Earnings',
                ),
              ],
              _ => const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.add_box_outlined),
                  selectedIcon: Icon(Icons.add_box),
                  label: 'New Delivery',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history_outlined),
                  selectedIcon: Icon(Icons.history),
                  label: 'History',
                ),
                NavigationDestination(
                  icon: Icon(Icons.route_outlined),
                  selectedIcon: Icon(Icons.route),
                  label: 'My Route',
                ),
              ],
            };

            return Scaffold(
              body: navigationShell,
              bottomNavigationBar: NavigationBar(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: navigationShell.goBranch,
                destinations: destinations,
              ),
            );
          },
          branches: switch (auth.role) {
            'admin' => [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/admin',
                    builder: (context, state) =>
                        AdminDashboardScreen(auth: auth),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/admin/deliveries',
                    builder: (context, state) => const AdminDeliveriesScreen(),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/admin/map',
                    builder: (context, state) =>
                        const DeliveryMapScreen(adminView: true),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/admin/personnel',
                    builder: (context, state) => const AdminPersonnelScreen(),
                  ),
                ],
              ),
            ],
            'delivery' => [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/route',
                    builder: (context, state) => const RouteScreen(),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/route/map',
                    builder: (context, state) =>
                        const DeliveryMapScreen(adminView: false),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/route/stops',
                    builder: (context, state) => const DeliveryStopsScreen(),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/earnings',
                    builder: (context, state) => const DeliveryEarningsScreen(),
                  ),
                ],
              ),
            ],
            _ => [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/',
                    builder: (context, state) => DashboardScreen(
                      onCreateDelivery: () => context.go('/create'),
                    ),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/create',
                    builder: (context, state) => const CreateDeliveryScreen(),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/history',
                    builder: (context, state) => const HistoryScreen(),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/route',
                    builder: (context, state) => const RouteScreen(),
                  ),
                ],
              ),
            ],
          },
        ),
      ],
    );

    return MaterialApp.router(
      title: 'Transitzone',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
