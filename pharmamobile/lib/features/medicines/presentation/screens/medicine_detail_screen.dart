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

class MedicineDetailScreen extends ConsumerWidget {
  final String id;

  const MedicineDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medicine = ref
        .watch(medicinesProvider)
        .medicines
        .where((m) => m.id == id)
        .firstOrNull;
    final role = ref.watch(authProvider).user?.role;
    final canEdit = role == AppConstants.roleAdmin ||
        role == AppConstants.rolePharmacien;

    if (medicine == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Médicament')),
        body: const AppErrorWidget(message: 'Médicament introuvable'),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(medicine.nom),
        actions: [
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/medicines/$id/edit'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Stock status header
            _StockHeader(medicine: medicine),
            const SizedBox(height: 20),

            // Details card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Informations',
                        style: Theme.of(context).textTheme.titleMedium),
                    const Divider(height: 20),
                    _DetailRow(label: 'Nom', value: medicine.nom),
                    if (medicine.dci != null)
                      _DetailRow(label: 'DCI', value: medicine.dci!),
                    _DetailRow(label: 'Forme', value: medicine.forme),
                    if (medicine.dosage != null)
                      _DetailRow(label: 'Dosage', value: medicine.dosage!),
                    if (medicine.categorie != null)
                      _DetailRow(label: 'Catégorie', value: medicine.categorie!),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Pricing card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tarification',
                        style: Theme.of(context).textTheme.titleMedium),
                    const Divider(height: 20),
                    _DetailRow(
                        label: 'Prix de vente',
                        value: AppUtils.formatCurrency(medicine.prixVente),
                        valueColor: AppTheme.primary),
                    _DetailRow(
                        label: "Prix d'achat",
                        value: AppUtils.formatCurrency(medicine.prixAchat)),
                    _DetailRow(
                        label: 'Marge',
                        value: AppUtils.formatCurrency(
                            medicine.prixVente - medicine.prixAchat),
                        valueColor: AppTheme.success),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Stock card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Stock',
                        style: Theme.of(context).textTheme.titleMedium),
                    const Divider(height: 20),
                    _DetailRow(
                      label: 'Stock actuel',
                      value: '${medicine.stockTotal} unités',
                      valueColor: medicine.isOutOfStock
                          ? AppTheme.error
                          : medicine.isLowStock
                              ? AppTheme.warning
                              : AppTheme.success,
                    ),
                    _DetailRow(
                        label: "Seuil d'alerte",
                        value: '${medicine.seuilAlerte} unités'),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => context.push('/medicines/$id/lots'),
                        icon: const Icon(Icons.inventory_2_outlined),
                        label: const Text('Gérer les lots détaillés'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (canEdit) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => _confirmDelete(context, ref),
                icon: const Icon(Icons.delete_outline, color: AppTheme.error),
                label: const Text('Supprimer ce médicament',
                    style: TextStyle(color: AppTheme.error)),
                style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppTheme.error)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer le médicament'),
        content: const Text(
            'Cette action est irréversible. Confirmer la suppression ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer',
                style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success =
          await ref.read(medicinesProvider.notifier).delete(id);
      if (success && context.mounted) context.pop();
    }
  }
}

class _StockHeader extends StatelessWidget {
  final MedicineModel medicine;

  const _StockHeader({required this.medicine});

  @override
  Widget build(BuildContext context) {
    final color = medicine.isOutOfStock
        ? AppTheme.error
        : medicine.isLowStock
            ? AppTheme.warning
            : AppTheme.success;
    final label = medicine.isOutOfStock
        ? 'Rupture de stock'
        : medicine.isLowStock
            ? 'Stock faible'
            : 'En stock';
    final icon = medicine.isOutOfStock
        ? Icons.remove_shopping_cart
        : medicine.isLowStock
            ? Icons.warning_amber
            : Icons.check_circle;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 16)),
              Text('${medicine.stockTotal} unités disponibles',
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 14)),
          Text(value,
              style: TextStyle(
                  color: valueColor ?? AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14)),
        ],
      ),
    );
  }
}
