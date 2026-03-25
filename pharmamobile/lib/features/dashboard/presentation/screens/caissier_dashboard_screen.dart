import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../sales/data/repositories/sales_provider.dart';
import '../../../commandes/data/repositories/commandes_repository.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/app_drawer.dart';

class CaissierDashboardScreen extends ConsumerWidget {
  const CaissierDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final salesState = ref.watch(salesProvider);
    final commandesState = ref.watch(commandesProvider);

    final todaySales = salesState.sales.where((s) {
      if (s.createdAt == null || s.statut != 'valide') return false;
      final d = DateTime.tryParse(s.createdAt!);
      if (d == null) return false;
      final now = DateTime.now();
      return d.day == now.day && d.month == now.month && d.year == now.year;
    }).toList();

    final todayCA =
        todaySales.fold<double>(0, (sum, s) => sum + s.total);
    final pendingCommandes = commandesState.envoyees;

    return Scaffold(
      appBar: AppBar(title: const Text('Caisse')),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/sales/new'),
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle vente'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.read(salesProvider.notifier).load();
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
                      colors: [Color(0xFF6A1B9A), Color(0xFF7B1FA2)]),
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
                          Text(
                            AppUtils.formatDateTimeFromDate(DateTime.now()),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.point_of_sale,
                        color: Colors.white, size: 36),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Today stats
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
                children: [
                  StatCard(
                    title: "CA aujourd'hui",
                    value: AppUtils.formatCurrency(todayCA),
                    icon: Icons.payments_outlined,
                    color: AppTheme.success,
                  ),
                  StatCard(
                    title: 'Ventes du jour',
                    value: '${todaySales.length}',
                    icon: Icons.receipt_outlined,
                    color: AppTheme.primary,
                    onTap: () => context.push('/sales'),
                  ),
                  StatCard(
                    title: 'Commandes en attente',
                    value: '${pendingCommandes.length}',
                    icon: Icons.hourglass_empty,
                    color: AppTheme.warning,
                    subtitle: pendingCommandes.isNotEmpty ? 'URGENT' : null,
                    onTap: () => context.push('/commandes'),
                  ),
                  StatCard(
                    title: 'Total ventes',
                    value: '${salesState.sales.length}',
                    icon: Icons.history,
                    color: Colors.indigo,
                    onTap: () => context.push('/sales'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Pending commandes — priority section
              if (pendingCommandes.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.warning.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppTheme.warning.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_active,
                          color: AppTheme.warning),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${pendingCommandes.length} commande(s) prête(s) à encaisser',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.warning),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push('/commandes'),
                        child: const Text('Voir'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ...pendingCommandes.take(3).map((c) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: AppTheme.warning,
                              child: Icon(Icons.receipt_long,
                                  color: Colors.white, size: 18),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(c.reference,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  Text(c.patientNom ?? '—',
                                      style: const TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 13)),
                                ],
                              ),
                            ),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    AppUtils.formatCurrency(c.total),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primary),
                                  ),
                                  const SizedBox(height: 4),
                                  SizedBox(
                                    height: 32,
                                    child: ElevatedButton(
                                      onPressed: () async {
                                        final ok = await ref
                                            .read(commandesProvider.notifier)
                                            .encaisser(c.id);
                                        if (ok && context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(const SnackBar(
                                            content: Text(
                                                'Commande encaissée !'),
                                            backgroundColor: AppTheme.success,
                                          ));
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.success,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12),
                                          minimumSize: const Size(0, 32),
                                          textStyle:
                                              const TextStyle(fontSize: 12)),
                                      child: const Text('Encaisser'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
                const SizedBox(height: 20),
              ],

              // Recent sales today
              SectionHeader(
                  title: 'Ventes du jour',
                  actionLabel: 'Historique',
                  onAction: () => context.push('/sales')),
              if (todaySales.isEmpty)
                const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Aucune vente aujourd\'hui',
                  subtitle: 'Commencez par enregistrer une vente',
                )
              else
                ...todaySales.take(5).map((s) => Card(
                      margin: const EdgeInsets.only(bottom: 6),
                      child: ListTile(
                        dense: true,
                        leading: const CircleAvatar(
                          backgroundColor: AppTheme.secondary,
                          child: Icon(Icons.check, color: AppTheme.success),
                        ),
                        title: Text(s.reference,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600)),
                        subtitle: Text(
                            AppUtils.formatDateTime(s.createdAt)),
                        trailing: Text(
                          AppUtils.formatCurrency(s.total),
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary),
                        ),
                        onTap: () =>
                            context.push('/sales/${s.id}/receipt'),
                      ),
                    )),
            ],
          ),
        ),
      ),
    );
  }
}
