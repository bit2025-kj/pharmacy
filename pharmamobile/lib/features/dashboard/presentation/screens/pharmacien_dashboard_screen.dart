import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../medicines/data/repositories/medicines_provider.dart';
import '../../../alerts/data/repositories/alerts_repository.dart';
import '../../../commandes/data/repositories/commandes_repository.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/app_drawer.dart';

class PharmacienDashboardScreen extends ConsumerWidget {
  const PharmacienDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final medsState = ref.watch(medicinesProvider);
    final alertsState = ref.watch(alertsProvider);
    final commandesState = ref.watch(commandesProvider);

    final lowStockMeds =
        medsState.medicines.where((m) => m.isLowStock).toList();
    final myDraftCommandes = commandesState.brouillons;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Espace Pharmacien'),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () => context.push('/alerts'),
              ),
              if (alertsState.unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                        color: AppTheme.error, shape: BoxShape.circle),
                    child: Text('${alertsState.unreadCount}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
            ],
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.read(medicinesProvider.notifier).load();
          ref.read(alertsProvider.notifier).load();
          ref.read(commandesProvider.notifier).load();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF1565C0), Color(0xFF1976D2)]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Bonjour, ${user?.nom ?? ''} 👋',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18)),
                          const SizedBox(height: 4),
                          const Text('Pharmacien',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 13)),
                        ],
                      ),
                    ),
                    const Icon(Icons.science,
                        color: Colors.white, size: 36),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Stats
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
                children: [
                  StatCard(
                    title: 'Médicaments',
                    value: '${medsState.medicines.length}',
                    icon: Icons.medication_outlined,
                    color: Colors.blue,
                    onTap: () => context.push('/medicines'),
                  ),
                  StatCard(
                    title: 'Stock critique',
                    value: '${lowStockMeds.length}',
                    icon: Icons.warning_amber_outlined,
                    color: AppTheme.warning,
                  ),
                  StatCard(
                    title: 'Mes commandes',
                    value: '${commandesState.commandes.length}',
                    icon: Icons.receipt_long_outlined,
                    color: AppTheme.primary,
                    onTap: () => context.push('/commandes'),
                  ),
                  StatCard(
                    title: 'Alertes',
                    value: '${alertsState.unreadCount}',
                    icon: Icons.notifications_active_outlined,
                    color: AppTheme.error,
                    onTap: () => context.push('/alerts'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Quick actions
              const SectionHeader(title: 'Actions rapides'),
              Row(
                children: [
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.receipt_long,
                      label: 'Nouvelle commande',
                      color: AppTheme.primary,
                      onTap: () => context.push('/commandes/new'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.add_box_outlined,
                      label: 'Ajouter médicament',
                      color: Colors.blue,
                      onTap: () => context.push('/medicines/new'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Draft commandes
              if (myDraftCommandes.isNotEmpty) ...[
                SectionHeader(
                    title: 'Brouillons (${myDraftCommandes.length})',
                    actionLabel: 'Voir tout',
                    onAction: () => context.push('/commandes')),
                ...myDraftCommandes.take(3).map((c) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppTheme.secondary,
                          child: Icon(Icons.edit_note,
                              color: AppTheme.primary),
                        ),
                        title: Text(c.reference,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600)),
                        subtitle: Text(c.patientNom ?? '—'),
                        trailing: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(AppUtils.formatCurrency(c.total),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primary)),
                            const SizedBox(height: 4),
                            const StatusChip(status: 'brouillon'),
                          ],
                        ),
                        onTap: () =>
                            context.push('/commandes/${c.id}/edit'),
                      ),
                    )),
                const SizedBox(height: 20),
              ],

              // Low stock
              if (lowStockMeds.isNotEmpty) ...[
                SectionHeader(
                    title: 'Médicaments en rupture / stock bas',
                    actionLabel: 'Voir tout',
                    onAction: () => context.push('/medicines')),
                ...lowStockMeds.take(4).map((m) => Card(
                      margin: const EdgeInsets.only(bottom: 6),
                      child: ListTile(
                        dense: true,
                        leading: Icon(
                          m.isOutOfStock
                              ? Icons.remove_shopping_cart
                              : Icons.warning_amber,
                          color: m.isOutOfStock
                              ? AppTheme.error
                              : AppTheme.warning,
                        ),
                        title: Text(m.nom,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600)),
                        subtitle: Text(m.isOutOfStock
                            ? 'Rupture de stock'
                            : 'Stock: ${m.stockTotal} restant(s)'),
                        onTap: () => context.push('/medicines/${m.id}'),
                      ),
                    )),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
