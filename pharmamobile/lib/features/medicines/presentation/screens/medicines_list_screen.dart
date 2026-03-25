import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/medicine_model.dart';
import '../../data/repositories/medicines_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/app_drawer.dart';

class MedicinesListScreen extends ConsumerStatefulWidget {
  const MedicinesListScreen({super.key});

  @override
  ConsumerState<MedicinesListScreen> createState() =>
      _MedicinesListScreenState();
}

class _MedicinesListScreenState extends ConsumerState<MedicinesListScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(medicinesProvider);
    final role = ref.watch(authProvider).user?.role;
    final canEdit = role == AppConstants.roleAdmin ||
        role == AppConstants.rolePharmacien;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Médicaments'),
        actions: [
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Ajouter',
              onPressed: () => context.push('/medicines/new'),
            ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Rechercher un médicament...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          ref.read(medicinesProvider.notifier).search('');
                        },
                      )
                    : null,
              ),
              onChanged: (v) =>
                  ref.read(medicinesProvider.notifier).search(v),
            ),
          ),

          if (state.isLoading)
            const Expanded(child: AppLoading())
          else if (state.error != null)
            Expanded(
                child: AppErrorWidget(
                    message: state.error!,
                    onRetry: () =>
                        ref.read(medicinesProvider.notifier).load()))
          else if (state.filtered.isEmpty)
            Expanded(
              child: EmptyState(
                icon: Icons.medication_outlined,
                title: 'Aucun médicament trouvé',
                subtitle: state.searchQuery.isNotEmpty
                    ? 'Essayez un autre terme de recherche'
                    : 'Commencez par ajouter des médicaments',
                action: canEdit
                    ? ElevatedButton.icon(
                        onPressed: () => context.push('/medicines/new'),
                        icon: const Icon(Icons.add),
                        label: const Text('Ajouter'),
                      )
                    : null,
              ),
            )
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(medicinesProvider.notifier).load(),
                child: ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: state.filtered.length,
                  itemBuilder: (_, i) {
                    final m = state.filtered[i];
                    return _MedicineCard(
                        medicine: m, canEdit: canEdit);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MedicineCard extends StatelessWidget {
  final MedicineModel medicine;
  final bool canEdit;

  const _MedicineCard({required this.medicine, required this.canEdit});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => context.push('/medicines/${medicine.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: medicine.isOutOfStock
                      ? AppTheme.error.withValues(alpha: 0.1)
                      : medicine.isLowStock
                          ? AppTheme.warning.withValues(alpha: 0.1)
                          : AppTheme.secondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.medication,
                  color: medicine.isOutOfStock
                      ? AppTheme.error
                      : medicine.isLowStock
                          ? AppTheme.warning
                          : AppTheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(medicine.nom,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontSize: 15,
                                  color: AppTheme.textPrimary,
                                ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    if (medicine.dci != null)
                      Text(medicine.dci!,
                          style: Theme.of(context).textTheme.bodyMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _InfoChip(label: medicine.forme),
                        const SizedBox(width: 6),
                        _InfoChip(
                          label: medicine.isOutOfStock
                              ? 'Rupture'
                              : 'Stock: ${medicine.stockTotal}',
                          color: medicine.isOutOfStock
                              ? AppTheme.error
                              : medicine.isLowStock
                                  ? AppTheme.warning
                                  : AppTheme.success,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AppUtils.formatCurrency(medicine.prixVente),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w700),
                  ),
                  if (canEdit)
                    IconButton(
                      icon: const Icon(Icons.edit_outlined,
                          size: 18, color: AppTheme.textSecondary),
                      onPressed: () =>
                          context.push('/medicines/${medicine.id}/edit'),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final Color? color;

  const _InfoChip({required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppTheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label,
          style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
