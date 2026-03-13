import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../core/config/theme.dart';

class LayoutScreen extends StatelessWidget {
  final Widget child;
  
  const LayoutScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    List<NavigationDestination> destinations = [];
    
    if (auth.isAdmin) {
      destinations = const [
        NavigationDestination(icon: Icon(LucideIcons.layoutDashboard), label: 'Dashboard'),
        NavigationDestination(icon: Icon(LucideIcons.pill), label: 'Médicaments'),
        NavigationDestination(icon: Icon(LucideIcons.shoppingCart), label: 'Ventes'),
        NavigationDestination(icon: Icon(LucideIcons.bell), label: 'Alertes'),
      ];
    } else if (auth.isPharmacien) {
      destinations = const [
        NavigationDestination(icon: Icon(LucideIcons.layoutDashboard), label: 'Dashboard'),
        NavigationDestination(icon: Icon(LucideIcons.fileText), label: 'Ordonnances'),
        NavigationDestination(icon: Icon(LucideIcons.pill), label: 'Stock'),
        NavigationDestination(icon: Icon(LucideIcons.bell), label: 'Alertes'),
      ];
    } else if (auth.isCaissier) {
      destinations = const [
        NavigationDestination(icon: Icon(LucideIcons.layoutDashboard), label: 'Dashboard'),
        NavigationDestination(icon: Icon(LucideIcons.plusCircle), label: 'Nouvelle Vente'),
        NavigationDestination(icon: Icon(LucideIcons.inbox), label: 'À Encaisser'),
        NavigationDestination(icon: Icon(LucideIcons.history), label: 'Historique'),
      ];
    }

    return Scaffold(
      drawer: NavigationDrawer(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppTheme.primaryColor),
            accountName: Text(user?.nom ?? 'Utilisateur'),
            accountEmail: Text(user?.role.toUpperCase() ?? ''),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(LucideIcons.user, color: AppTheme.primaryColor, size: 32),
            ),
          ),
          ListTile(
            leading: const Icon(LucideIcons.logOut),
            title: const Text('Déconnexion'),
            onTap: () {
              Navigator.pop(context); // close drawer
              auth.logout();
            },
          )
        ],
      ),
      body: child,
      // Placeholder indexing logic, mapping Routes to Indices
      // A more robust GoRouter StatefulShellRoute approach could be used here.
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0, 
        onDestinationSelected: (idx) {
          // Add navigation logic based on role and idx
        },
        destinations: destinations,
      ),
    );
  }
}
