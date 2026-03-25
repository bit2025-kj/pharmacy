import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/repositories/sales_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/app_drawer.dart';

class SalesListScreen extends ConsumerStatefulWidget {
  const SalesListScreen({super.key});

  @override
  ConsumerState<SalesListScreen> createState() => _SalesListScreenState();
}

class _SalesListScreenState extends ConsumerState<SalesListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(salesProvider);

    final all = state.sales;
    final valides = state.sales.where((s) => s.statut == 'valide').toList();
    final annulees = state.sales.where((s) => s.statut == 'annule').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ventes'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: [
            Tab(text: 'Toutes (${all.length})'),
            Tab(text: 'Validées (${valides.length})'),
            Tab(text: 'Annulées (${annulees.length})'),
          ],
        ),
      ),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/sales/new'),
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle vente'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
      body: state.isLoading
          ? const AppLoading()
          : state.error != null
              ? AppErrorWidget(
                  message: state.error!,
                  onRetry: () => ref.read(salesProvider.notifier).load())
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _SalesList(sales: all),
                    _SalesList(sales: valides),
                    _SalesList(sales: annulees),
                  ],
                ),
    );
  }
}

class _SalesList extends ConsumerWidget {
  final List sales;
  const _SalesList({required this.sales});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (sales.isEmpty) {
      return const EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'Aucune vente',
      );
    }
    return RefreshIndicator(
      onRefresh: () => ref.read(salesProvider.notifier).load(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: sales.length,
        itemBuilder: (_, i) {
          final sale = sales[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: sale.statut == 'valide'
                      ? AppTheme.success.withValues(alpha: 0.1)
                      : AppTheme.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  sale.statut == 'valide'
                      ? Icons.check_circle
                      : Icons.cancel,
                  color: sale.statut == 'valide'
                      ? AppTheme.success
                      : AppTheme.error,
                ),
              ),
              title: Text(sale.reference,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppUtils.formatDateTime(sale.createdAt),
                      style: const TextStyle(fontSize: 12)),
                  Text(
                      '${sale.items.length} article(s) • ${sale.modePaiement}',
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary)),
                ],
              ),
              trailing: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AppUtils.formatCurrency(sale.total),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary),
                  ),
                  const SizedBox(height: 4),
                  StatusChip(status: sale.statut),
                ],
              ),
              onTap: () => context.push('/sales/${sale.id}/receipt'),
            ),
          );
        },
      ),
    );
  }
}
