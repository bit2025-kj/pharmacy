import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/repositories/commandes_repository.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/app_drawer.dart';

class CommandesListScreen extends ConsumerStatefulWidget {
  const CommandesListScreen({super.key});

  @override
  ConsumerState<CommandesListScreen> createState() =>
      _CommandesListScreenState();
}

class _CommandesListScreenState extends ConsumerState<CommandesListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(commandesProvider);
    final role = ref.watch(authProvider).user?.role;
    final canCreate = role == AppConstants.roleAdmin ||
        role == AppConstants.rolePharmacien;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Commandes'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Tous'),
            Tab(text: 'Brouillons'),
            Tab(text: 'En attente'),
            Tab(text: 'Encaissés'),
          ],
        ),
      ),
      drawer: const AppDrawer(),
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/commandes/new'),
              icon: const Icon(Icons.add),
              label: const Text('Nouvelle commande'),
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
            )
          : null,
      body: state.isLoading
          ? const AppLoading()
          : state.error != null
              ? AppErrorWidget(
                  message: state.error!,
                  onRetry: () => ref.read(commandesProvider.notifier).load())
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _CommandesList(
                        commandes: state.commandes, role: role),
                    _CommandesList(
                        commandes: state.brouillons, role: role),
                    _CommandesList(
                        commandes: state.envoyees, role: role),
                    _CommandesList(
                        commandes: state.commandes
                            .where((c) => c.isPaid)
                            .toList(),
                        role: role),
                  ],
                ),
    );
  }
}

class _CommandesList extends ConsumerWidget {
  final List commandes;
  final String? role;

  const _CommandesList({required this.commandes, this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (commandes.isEmpty) {
      return const EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'Aucune commande',
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(commandesProvider.notifier).load(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: commandes.length,
        itemBuilder: (_, i) {
          final c = commandes[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () => _showCommandeActions(context, ref, c, role),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(c.reference,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700)),
                        StatusChip(status: c.statut),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (c.patientNom != null)
                      Text('Patient: ${c.patientNom}',
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 13)),
                    Text('${c.items.length} article(s)',
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 13)),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(AppUtils.formatDateTime(c.createdAt),
                            style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary)),
                        Text(
                          AppUtils.formatCurrency(c.total),
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary),
                        ),
                      ],
                    ),
                    // Action buttons
                    const SizedBox(height: 8),
                    _ActionButtons(commande: c, role: role),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showCommandeActions(
      BuildContext context, WidgetRef ref, dynamic c, String? role) {
    // Navigate to edit for drafts
    if (c.isDraft &&
        (role == AppConstants.roleAdmin ||
            role == AppConstants.rolePharmacien)) {
      context.push('/commandes/${c.id}/edit');
    }
  }
}

class _ActionButtons extends ConsumerWidget {
  final dynamic commande;
  final String? role;

  const _ActionButtons({required this.commande, this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canSend = commande.isDraft &&
        (role == AppConstants.roleAdmin ||
            role == AppConstants.rolePharmacien);
    final canEncaisser = commande.isSent &&
        (role == AppConstants.roleAdmin ||
            role == AppConstants.roleCaissier);

    if (!canSend && !canEncaisser) return const SizedBox.shrink();

    return Row(
      children: [
        if (canSend) ...[
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () async {
                final ok = await ref
                    .read(commandesProvider.notifier)
                    .send(commande.id);
                if (ok && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Commande envoyée au caissier'),
                        backgroundColor: AppTheme.success),
                  );
                }
              },
              icon: const Icon(Icons.send, size: 16),
              label: const Text('Envoyer'),
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  textStyle: const TextStyle(fontSize: 13)),
            ),
          ),
          if (canEncaisser) const SizedBox(width: 8),
        ],
        if (canEncaisser)
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () async {
                final ok = await ref
                    .read(commandesProvider.notifier)
                    .encaisser(commande.id);
                if (ok && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Commande encaissée avec succès'),
                        backgroundColor: AppTheme.success),
                  );
                }
              },
              icon: const Icon(Icons.payments, size: 16),
              label: const Text('Encaisser'),
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  backgroundColor: AppTheme.success,
                  textStyle: const TextStyle(fontSize: 13)),
            ),
          ),
      ],
    );
  }
}
