import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_utils.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final role = user?.role ?? '';

    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppTheme.primary),
            accountName: Text(user?.nom ?? '',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            accountEmail: Text(user?.email ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                (user?.nom.isNotEmpty == true)
                    ? user!.nom[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                    color: AppTheme.primary,
                    fontSize: 24,
                    fontWeight: FontWeight.w700),
              ),
            ),
            otherAccountsPictures: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  AppUtils.capitalize(role),
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Tableau de bord
                _DrawerItem(
                  icon: Icons.dashboard_outlined,
                  label: 'Tableau de bord',
                  onTap: () {
                    context.pop();
                    switch (role) {
                      case AppConstants.roleAdmin:
                        context.go('/admin');
                        break;
                      case AppConstants.rolePharmacien:
                        context.go('/pharmacien');
                        break;
                      case AppConstants.roleCaissier:
                        context.go('/caissier');
                        break;
                    }
                  },
                ),
                // Médicaments - tous les rôles
                _DrawerItem(
                  icon: Icons.medication_outlined,
                  label: 'Médicaments',
                  onTap: () {
                    context.pop();
                    context.push('/medicines');
                  },
                ),
                // Ventes - admin et caissier
                if (role == AppConstants.roleAdmin ||
                    role == AppConstants.roleCaissier)
                  _DrawerItem(
                    icon: Icons.point_of_sale_outlined,
                    label: 'Ventes',
                    onTap: () {
                      context.pop();
                      context.push('/sales');
                    },
                  ),
                // Commandes - tous les rôles
                _DrawerItem(
                  icon: Icons.receipt_long_outlined,
                  label: 'Commandes',
                  onTap: () {
                    context.pop();
                    context.push('/commandes');
                  },
                ),
                // Alertes - admin et pharmacien
                if (role == AppConstants.roleAdmin ||
                    role == AppConstants.rolePharmacien)
                  _DrawerItem(
                    icon: Icons.notifications_outlined,
                    label: 'Alertes',
                    onTap: () {
                      context.pop();
                      context.push('/alerts');
                    },
                  ),
                // Rapports - admin et pharmacien
                if (role == AppConstants.roleAdmin ||
                    role == AppConstants.rolePharmacien)
                  _DrawerItem(
                    icon: Icons.bar_chart,
                    label: 'Rapports & Stats',
                    onTap: () {
                      context.pop();
                      context.push('/reports');
                    },
                  ),
                // Stock - admin et pharmacien
                if (role == AppConstants.roleAdmin ||
                    role == AppConstants.rolePharmacien)
                  _DrawerItem(
                    icon: Icons.inventory_2_outlined,
                    label: 'Stock',
                    onTap: () {
                      context.pop();
                      context.push('/stock');
                    },
                  ),
                // Ordonnance - pharmacien seulement
                if (role == AppConstants.rolePharmacien)
                  _DrawerItem(
                    icon: Icons.receipt_outlined,
                    label: 'Nouvelle ordonnance',
                    onTap: () {
                      context.pop();
                      context.push('/ordonnance');
                    },
                  ),
                // Historique des ventes - caissier seulement
                if (role == AppConstants.roleCaissier)
                  _DrawerItem(
                    icon: Icons.history_outlined,
                    label: 'Historique des ventes',
                    onTap: () {
                      context.pop();
                      context.push('/sales');
                    },
                  ),
                // Stock consultation - caissier (lecture seule)
                if (role == AppConstants.roleCaissier)
                  _DrawerItem(
                    icon: Icons.inventory_outlined,
                    label: 'Consulter le stock',
                    onTap: () {
                      context.pop();
                      context.push('/stock');
                    },
                  ),
                // Utilisateurs - admin seulement
                if (role == AppConstants.roleAdmin)
                  _DrawerItem(
                    icon: Icons.people_outlined,
                    label: 'Utilisateurs',
                    onTap: () {
                      context.pop();
                      context.push('/admin/users');
                    },
                  ),
                // Journal d'activités - admin seulement
                if (role == AppConstants.roleAdmin)
                  _DrawerItem(
                    icon: Icons.history,
                    label: 'Journal d\'activités',
                    onTap: () {
                      context.pop();
                      context.push('/admin/activity');
                    },
                  ),
                const Divider(),
                // Profil - tous les rôles
                _DrawerItem(
                  icon: Icons.person_outline,
                  label: 'Mon profil',
                  onTap: () {
                    context.pop();
                    context.push('/profile');
                  },
                ),

                _DrawerItem(
                  icon: Icons.logout,
                  label: 'Déconnexion',
                  color: AppTheme.error,
                  onTap: () async {
                    await ref.read(authProvider.notifier).logout();
                    if (context.mounted) context.go('/login');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _DrawerItem(
      {required this.icon,
      required this.label,
      required this.onTap,
      this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppTheme.textPrimary;
    return ListTile(
      leading: Icon(icon, color: c),
      title: Text(label,
          style: TextStyle(color: c, fontWeight: FontWeight.w500)),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
    );
  }
}
