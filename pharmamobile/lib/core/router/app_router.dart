import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacymanager_bf/features/commandes/presentation/screens/commande_form_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/profile_screen.dart';
import '../../features/auth/presentation/screens/change_password_screen.dart';
import '../../features/dashboard/presentation/screens/admin_dashboard_screen.dart';
import '../../features/dashboard/presentation/screens/pharmacien_dashboard_screen.dart';
import '../../features/dashboard/presentation/screens/caissier_dashboard_screen.dart';
import '../../features/medicines/presentation/screens/medicines_list_screen.dart';
import '../../features/medicines/presentation/screens/medicine_form_screen.dart';
import '../../features/medicines/presentation/screens/medicine_detail_screen.dart';
import '../../features/sales/presentation/screens/sales_list_screen.dart';
import '../../features/sales/presentation/screens/new_sale_screen.dart';
import '../../features/sales/presentation/screens/sale_receipt_screen.dart';
import '../../features/commandes/presentation/screens/commandes_list_screen.dart';
import '../../features/commandes/presentation/screens/ordonnance_screen.dart';
import '../../features/alerts/presentation/screens/alerts_screen.dart';
import '../../features/users/presentation/screens/users_list_screen.dart';
import '../../features/users/presentation/screens/user_form_screen.dart';
import '../../features/activities/presentation/screens/activity_log_screen.dart';
import '../../features/reports/presentation/screens/reports_screen.dart';
import '../../features/stock/presentation/screens/stock_screen.dart';
import '../../features/stock/presentation/screens/add_lot_screen.dart';
import '../../features/stock/presentation/screens/medicine_lots_screen.dart';
import '../../core/constants/app_constants.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggedIn = authState.isAuthenticated;
      final isLoginRoute = state.matchedLocation == '/login';

      if (!isLoggedIn && !isLoginRoute) return '/login';
      if (isLoggedIn && isLoginRoute) {
        final role = authState.user?.role;
        return _homeRouteForRole(role);
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),

      // Admin routes
      GoRoute(
          path: '/admin',
          builder: (_, __) => const AdminDashboardScreen(),
          routes: [
            GoRoute(
                path: 'users',
                builder: (_, __) => const UsersListScreen(),
                routes: [
                  GoRoute(
                      path: 'new',
                      builder: (_, __) => const UserFormScreen()),
                  GoRoute(
                      path: ':id/edit',
                      builder: (_, state) =>
                          UserFormScreen(userId: state.pathParameters['id'])),
                ]),
            GoRoute(
                path: 'activity',
                builder: (_, __) => const ActivityLogScreen(),
            ),
          ]),

      // Pharmacien routes
      GoRoute(
          path: '/pharmacien',
          builder: (_, __) => const PharmacienDashboardScreen()),

      // Caissier routes
      GoRoute(
          path: '/caissier',
          builder: (_, __) => const CaissierDashboardScreen()),

      // Shared routes
      GoRoute(
          path: '/medicines',
          builder: (_, __) => const MedicinesListScreen(),
          routes: [
            GoRoute(path: 'new', builder: (_, __) => const MedicineFormScreen()),
            GoRoute(
                path: ':id',
                builder: (_, state) =>
                    MedicineDetailScreen(id: state.pathParameters['id']!)),
            GoRoute(
                path: ':id/edit',
                builder: (_, state) =>
                    MedicineFormScreen(medicineId: state.pathParameters['id'])),
            GoRoute(
                path: ':id/lots',
                builder: (_, state) =>
                    MedicineLotsScreen(medicineId: state.pathParameters['id']!)),
          ]),

      GoRoute(
          path: '/sales',
          builder: (_, __) => const SalesListScreen(),
          routes: [
            GoRoute(path: 'new', builder: (_, __) => const NewSaleScreen()),
            GoRoute(
                path: ':id/receipt',
                builder: (_, state) =>
                    SaleReceiptScreen(saleId: state.pathParameters['id']!)),
          ]),

      GoRoute(
          path: '/commandes',
          builder: (_, __) => const CommandesListScreen(),
          routes: [
            GoRoute(
                path: 'new', builder: (_, __) => const CommandeFormScreen()),
            GoRoute(
                path: ':id/edit',
                builder: (_, state) =>
                    CommandeFormScreen(commandeId: state.pathParameters['id'])),
          ]),

      GoRoute(
          path: '/stock',
          builder: (_, __) => const StockScreen(),
          routes: [
            GoRoute(path: 'add-lot', builder: (_, __) => const AddLotScreen()),
          ]),

      GoRoute(path: '/reports', builder: (_, __) => const ReportsScreen()),
      GoRoute(path: '/alerts', builder: (_, __) => const AlertsScreen()),
      GoRoute(path: '/ordonnance', builder: (_, __) => const OrdonnanceScreen()),
      GoRoute(
          path: '/profile',
          builder: (_, __) => const ProfileScreen(),
          routes: [
            GoRoute(
                path: 'change-password',
                builder: (_, __) => const ChangePasswordScreen()),
          ]),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page introuvable: ${state.error}')),
    ),
  );
});

String _homeRouteForRole(String? role) {
  switch (role) {
    case AppConstants.roleAdmin:
      return '/admin';
    case AppConstants.rolePharmacien:
      return '/pharmacien';
    case AppConstants.roleCaissier:
      return '/caissier';
    default:
      return '/login';
  }
}
