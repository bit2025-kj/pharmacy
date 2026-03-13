import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'core/config/theme.dart';
import 'providers/auth_provider.dart';

// Screens imports (to be created next)
import 'ui/screens/splash_screen.dart';
import 'ui/screens/auth/login_screen.dart';
import 'ui/screens/admin/admin_dashboard.dart';
import 'ui/screens/pharmacien/pharma_dashboard.dart';
import 'ui/screens/caissier/caissier_dashboard.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final authProvider = context.read<AuthProvider>();

    _router = GoRouter(
      initialLocation: '/login',
      refreshListenable: authProvider,
      redirect: (context, state) {
        final isLoggedIn = authProvider.isAuthenticated;
        final isLoggingIn = state.matchedLocation == '/login';
        final isSplash = state.matchedLocation == '/splash';
        
        if (authProvider.isLoading) return null;

        if (!isLoggedIn && !isLoggingIn && !isSplash) {
          return '/login';
        }

        if (isLoggedIn && (isLoggingIn || isSplash)) {
          switch (authProvider.user?.role) {
            case 'admin':
              return '/admin/dashboard';
            case 'pharmacien':
              return '/pharma/dashboard';
            case 'caissier':
              return '/caissier/dashboard';
            default:
              return '/login';
          }
        }
        return null;
      },
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        // Admin Routes
        GoRoute(
          path: '/admin/dashboard',
          builder: (context, state) => const AdminDashboardScreen(),
        ),
        // Pharma Routes
        GoRoute(
          path: '/pharma/dashboard',
          builder: (context, state) => const PharmaDashboardScreen(),
        ),
        // Caissier Routes
        GoRoute(
          path: '/caissier/dashboard',
          builder: (context, state) => const CaissierDashboardScreen(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PharmacyManager BF',
      theme: AppTheme.lightTheme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
