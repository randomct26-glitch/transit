import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'screens/create_delivery_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/history_screen.dart';
import 'screens/route_screen.dart';
import 'screens/login_screen.dart';
import 'screens/account_screen.dart';
import 'screens/admin_dashboard_screen.dart';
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
            state.uri.path != '/admin' &&
            state.uri.path != '/account') {
          return '/admin';
        }

        if (auth.role == 'delivery' &&
            state.uri.path != '/route' &&
            state.uri.path != '/account') {
          return '/route';
        }

        if (auth.role == 'customer' &&
            (state.uri.path == '/admin' || state.uri.path == '/route')) {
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
        GoRoute(
          path: '/admin',
          builder: (context, state) => AdminDashboardScreen(auth: auth),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return Scaffold(
              body: navigationShell,
              bottomNavigationBar: NavigationBar(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: navigationShell.goBranch,
                destinations: const [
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
              ),
            );
          },
          branches: [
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
