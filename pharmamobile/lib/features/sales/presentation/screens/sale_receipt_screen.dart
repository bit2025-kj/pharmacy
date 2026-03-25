import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/repositories/sales_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/common_widgets.dart';

class SaleReceiptScreen extends ConsumerWidget {
  final String saleId;

  const SaleReceiptScreen({super.key, required this.saleId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sale = ref
        .watch(salesProvider)
        .sales
        .where((s) => s.id == saleId)
        .firstOrNull;

    if (sale == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ticket de caisse')),
        body: AppErrorWidget(
          message: 'Vente introuvable',
          onRetry: () => ref.read(salesProvider.notifier).load(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ticket de caisse'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print_outlined),
            tooltip: 'Imprimer',
            onPressed: () => _printReceipt(context, ref),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Success banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: AppTheme.success.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.check_circle,
                      color: AppTheme.success, size: 48),
                  const SizedBox(height: 12),
                  const Text('Vente validée !',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: AppTheme.success)),
                  Text(
                    sale.reference,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Receipt card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text('PHARMACIE BF',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(color: AppTheme.primary)),
                    ),
                    Center(
                      child: Text(
                        AppUtils.formatDateTime(sale.createdAt),
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 12),
                      ),
                    ),
                    const Divider(height: 24),

                    // Items
                    ...sale.items.map((item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                  child: Text(
                                item.medicineNom ?? 'Médicament',
                                style: const TextStyle(fontSize: 14),
                              )),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${item.quantite} x ${AppUtils.formatCurrency(item.prixUnitaire)}',
                                    style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 12),
                                  ),
                                  Text(
                                    AppUtils.formatCurrency(item.sousTotal),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )),

                    const Divider(height: 24),

                    // Total
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('TOTAL',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16)),
                        Text(
                          AppUtils.formatCurrency(sale.total),
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                              color: AppTheme.primary),
                        ),
                      ],
                    ),

                    if (sale.montantRecu != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Reçu',
                              style: TextStyle(
                                  color: AppTheme.textSecondary)),
                          Text(AppUtils.formatCurrency(sale.montantRecu!)),
                        ],
                      ),
                    ],
                    if (sale.monnaie != null && sale.monnaie! > 0) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Monnaie',
                              style:
                                  TextStyle(color: AppTheme.textSecondary)),
                          Text(
                            AppUtils.formatCurrency(sale.monnaie!),
                            style: const TextStyle(
                                color: AppTheme.success,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 16),
                    Center(
                      child: Chip(
                        label: Text(
                          sale.modePaiement == 'especes'
                              ? 'Espèces'
                              : sale.modePaiement == 'mobile_money'
                                  ? 'Mobile Money'
                                  : 'Carte',
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: AppTheme.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Actions
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppButton(
                  label: 'Nouvelle vente',
                  icon: Icons.add,
                  onPressed: () => context.go('/sales/new'),
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'Historique',
                  isOutlined: true,
                  icon: Icons.history,
                  onPressed: () => context.go('/sales'),
                ),
              ],
            ),

            if (sale.statut == 'valide') ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => _confirmCancel(context, ref, saleId),
                icon: const Icon(Icons.cancel_outlined,
                    color: AppTheme.error),
                label: const Text('Annuler cette vente',
                    style: TextStyle(color: AppTheme.error)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _printReceipt(BuildContext context, WidgetRef ref) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Envoi vers l\'imprimante...')),
    );
  }

  Future<void> _confirmCancel(
      BuildContext context, WidgetRef ref, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Annuler la vente'),
        content: const Text(
            'Confirmer l\'annulation ? Le stock sera restauré.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Non')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Oui, annuler',
                style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(salesProvider.notifier).cancelSale(id);
      if (context.mounted) context.go('/sales');
    }
  }
}
