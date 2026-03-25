import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacymanager_bf/features/activities/data/providers/activity_provider.dart';
import 'package:pharmacymanager_bf/features/users/data/repositories/users_repository.dart';

import '../../../../shared/widgets/app_drawer.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';

class ActivityLogScreen extends ConsumerStatefulWidget {
  const ActivityLogScreen({super.key});

  @override
  ConsumerState<ActivityLogScreen> createState() => _ActivityLogScreenState();
}

class _ActivityLogScreenState extends ConsumerState<ActivityLogScreen> {
  String? _selectedUserId;
  String? _selectedAction;

  final List<String> _actions = [
    'Toutes actions',
    'CONNEXION',
    'DECONNEXION',
    'VENTE',
    'ANNULATION_VENTE',
    'AJOUT_STOCK',
    'RETRAIT_STOCK',
    'MODIF_MEDICAMENT',
    'CREATION_MEDICAMENT',
    'SUPPRESSION_MEDICAMENT',
    'CREATION_UTILISATEUR',
    'MODIF_UTILISATEUR',
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(usersProvider.notifier).load());
  }

  void _applyFilter() {
    ref.read(activityProvider.notifier).load(
          userId: _selectedUserId,
          action: _selectedAction == 'Toutes actions' ? null : _selectedAction,
        );
  }

  @override
  Widget build(BuildContext context) {
    final activityState = ref.watch(activityProvider);
    final usersState = ref.watch(usersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal d\'Activités'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(activityProvider.notifier).load(),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          // Filters
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Utilisateur',
                      prefixIcon: Icon(Icons.person, size: 20),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    ),
                    initialValue: _selectedUserId,
                    items: [
                      const DropdownMenuItem(
                          value: null, child: Text('Tous les utilisateurs')),
                      ...usersState.users.map((u) => DropdownMenuItem(
                            value: u.id,
                            child: Text(u.nom),
                          )),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedUserId = val);
                      _applyFilter();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Action',
                      prefixIcon: Icon(Icons.flash_on, size: 20),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    ),
                    initialValue: _selectedAction,
                    items: _actions.map((act) => DropdownMenuItem(
                          value: act == 'Toutes actions' ? null : act,
                          child: Text(act),
                        )).toList(),
                    onChanged: (val) {
                      setState(() => _selectedAction = val);
                      _applyFilter();
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // List
          Expanded(
            child: activityState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : activityState.error != null
                    ? Center(child: Text(activityState.error!, style: const TextStyle(color: AppTheme.error)))
                    : activityState.activities.isEmpty
                        ? const Center(child: Text('Aucune activité trouvée.'))
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: activityState.activities.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final log = activityState.activities[index];

                              final dateStr = log.createdAt != null
                                  ? AppUtils.formatDateTimeFromDate(DateTime.tryParse(log.createdAt!) ?? DateTime.now())
                                  : '';

                              final iconData = _getIconForAction(log.action);
                              final iconColor = _getColorForAction(log.action);

                              return Card(
                                margin: EdgeInsets.zero,
                                elevation: 0.5,
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: iconColor.withValues(alpha: 0.15),
                                        child: Icon(iconData, color: iconColor, size: 20),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    log.action,
                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                                  ),
                                                ),
                                                Text(dateStr, style: TextStyle(color: Colors.grey[600], fontSize: 11)),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Par: ${log.utilisateur?.nom ?? "Inconnu"} (${log.utilisateur?.role ?? "N/A"})',
                                              style: TextStyle(color: Colors.grey[800], fontSize: 12),
                                            ),
                                            if (log.details != null && log.details!.isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                log.details.toString(),
                                                style: TextStyle(color: Colors.grey[600], fontSize: 11, fontStyle: FontStyle.italic),
                                              ),
                                            ]
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForAction(String action) {
    if (action.contains('VENTE')) return Icons.point_of_sale;
    if (action.contains('STOCK')) return Icons.inventory_2;
    if (action.contains('CONNEXION') || action.contains('DECONNEXION')) return Icons.login;
    if (action.contains('UTILISATEUR')) return Icons.person;
    if (action.contains('MEDICAMENT')) return Icons.medication;
    return Icons.info_outline;
  }

  Color _getColorForAction(String action) {
    if (action.contains('ANNULATION') || action.contains('SUPPRESSION')) return AppTheme.error;
    if (action.contains('VENTE')) return AppTheme.primary;
    if (action.contains('AJOUT')) return AppTheme.success;
    if (action.contains('MODIF')) return AppTheme.warning;
    return Colors.grey[700]!;
  }
}
