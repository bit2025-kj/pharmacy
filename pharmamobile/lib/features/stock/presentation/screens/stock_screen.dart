import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/providers/stock_provider.dart';
import '../../../../shared/widgets/app_drawer.dart';
import '../../../../core/theme/app_theme.dart';

class StockScreen extends ConsumerWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stockState = ref.watch(stockProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Stocks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(stockProvider.notifier).load(),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/stock/add-lot'),
        child: const Icon(Icons.add),
      ),
      body: _buildBody(stockState, ref),
    );
  }

  Widget _buildBody(StockState state, WidgetRef ref) {
    if (state.isLoading && state.stockItems.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null && state.stockItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppTheme.error),
            const SizedBox(height: 16),
            Text(state.error!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.read(stockProvider.notifier).load(),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (state.stockItems.isEmpty) {
      return const Center(child: Text('Aucun stock trouvé.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.stockItems.length,
      itemBuilder: (context, index) {
        final item = state.stockItems[index];

        final Color tagColor;
        final String tagText;

        if (item.isOutOfStock) {
          tagColor = AppTheme.error;
          tagText = 'Rupture';
        } else if (item.isLowStock) {
          tagColor = AppTheme.warning;
          tagText = 'Stock bas';
        } else {
          tagColor = AppTheme.success;
          tagText = 'En stock';
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push('/medicines/${item.medicineId}/lots'),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.nom,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: tagColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: tagColor),
                        ),
                        child: Text(
                          tagText,
                          style: TextStyle(
                              color: tagColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('${item.forme} ${item.dosage ?? ""}',
                      style: const TextStyle(
                          fontSize: 13, color: AppTheme.textSecondary)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text('Stock: ${item.stockTotal}',
                          style: TextStyle(
                              color: tagColor,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(width: 16),
                      Text('Seuil: ${item.seuilAlerte}',
                          style: const TextStyle(
                              color: AppTheme.textSecondary)),
                      const Spacer(),
                      const Icon(Icons.chevron_right,
                          color: AppTheme.textSecondary, size: 18),
                      const Text('Lots',
                          style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

