import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/auth_provider.dart';
import '../../features/auth/login_screen.dart';
import '../../features/admin/admin_dashboard_screen.dart';
import '../../features/client/client_home_screen.dart';
import '../../features/admin/admin_services_screen.dart';
import '../../features/admin/add_service_screen.dart';
import '../../features/admin/admin_products_screen.dart';
import '../../features/admin/add_product_screen.dart';
import '../../features/admin/admin_agenda_screen.dart';
import '../../features/admin/admin_settings_screen.dart';
import '../../features/admin/admin_statistics_screen.dart';
import '../../features/admin/admin_hours_screen.dart';
import '../../features/admin/admin_barbers_screen.dart';
import '../../features/admin/privacy_screen.dart';
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: '/', // Parte da qui
    refreshListenable: authState,
    redirect: (context, state) {
      final isLoggedIn = authState.user != null;
      final isLoggingIn = state.uri.toString() == '/login';
      final isRoot = state.uri.toString() == '/';

      // 1. Se NON è loggato, deve per forza stare su /login
      if (!isLoggedIn) {
        return isLoggingIn ? null : '/login';
      }

      // 2. Se è loggato ma si trova su /login o su / (la radice vuota), 
      // lo smistiamo in base al suo ruolo!
      if (isLoggingIn || isRoot) {
        if (authState.userRole == 'admin') {
          return '/admin-dashboard';
        }
        return '/home';
      }

      // 3. Protezione: Se un cliente furbo prova ad andare su una pagina /admin... lo cacciamo
      if (state.uri.toString().startsWith('/admin') && authState.userRole != 'admin') {
        return '/home';
      }

      // 4. Altrimenti, lascialo andare dove ha cliccato
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const ClientHomeScreen(), // Sostituisci se l'hai chiamata diversamente
      ),
      GoRoute(
        path: '/admin-dashboard',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/services',
        builder: (context, state) => const AdminServicesScreen(),
      ),
      GoRoute(
        path: '/admin/services/add',
        builder: (context, state) => const AddServiceScreen(),
      ),
      GoRoute(
        path: '/admin/products',
        builder: (context, state) => const AdminProductsScreen(),
      ),
      GoRoute(
        path: '/admin/products/add',
        builder: (context, state) => const AddProductScreen(),
      ),
      GoRoute(
        path: '/admin/agenda',
        builder: (context, state) => const AdminAgendaScreen(),
      ),
      GoRoute(
        path: '/admin/settings',
        builder: (context, state) => const AdminSettingsScreen(),
      ),
      GoRoute(
        path: '/admin/statistics',
        builder: (context, state) => const AdminStatisticsScreen(),
      ),
      GoRoute(
        path: '/admin/settings/hours',
        builder: (context, state) => const AdminHoursScreen(),
      ),
      GoRoute(path: '/admin/barbers', 
      builder: (context, state) => const AdminBarbersScreen()
      ),
      GoRoute(path: '/admin/privacy', 
      builder: (context, state) => const PrivacyScreen()
      ),
    ],
  );
});