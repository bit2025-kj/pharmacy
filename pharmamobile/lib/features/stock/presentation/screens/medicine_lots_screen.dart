import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pharmacymanager_bf/features/medicines/data/repositories/medicines_provider.dart';
import '../../data/providers/lots_provider.dart';


import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';

class MedicineLotsScreen extends ConsumerStatefulWidget {
  final String medicineId;

  const MedicineLotsScreen({super.key, required this.medicineId});

  @override
  ConsumerState<MedicineLotsScreen> createState() => _MedicineLotsScreenState();
}

class _MedicineLotsScreenState extends ConsumerState<MedicineLotsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(lotsProvider.notifier).loadLotsForMedicine(widget.medicineId));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<LotsState>(lotsProvider, (prev, next) {
      if (next.error != null && next.error != prev?.error && next.lots.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!), backgroundColor: AppTheme.error),
        );
      }
    });

    final lotsState = ref.watch(lotsProvider);
    final medState = ref.watch(medicinesProvider);
    
    final medicine = medState.medicines.firstWhere(
      (m) => m.id == widget.medicineId,
      orElse: () => throw Exception('Médicament introuvable'),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Lots: ${medicine.nom}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(lotsProvider.notifier).loadLotsForMedicine(widget.medicineId),
          ),
        ],
      ),
      body: lotsState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : lotsState.error != null
              ? Center(child: Text(lotsState.error!, style: const TextStyle(color: AppTheme.error)))
              : lotsState.lots.isEmpty
                  ? const Center(child: Text('Aucun lot enregistré pour ce médicament.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: lotsState.lots.length,
                      itemBuilder: (context, index) {
                        final lot = lotsState.lots[index];
                        final isExpired = lot.dateExpiration != null &&
                            DateTime.parse(lot.dateExpiration!).isBefore(DateTime.now());

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Lot N° ${lot.numeroLot}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: lot.actif ? AppTheme.success.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(lot.actif ? 'Actif' : 'Désactivé',
                                          style: TextStyle(
                                              color: lot.actif ? AppTheme.success : Colors.grey[700],
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600)),
                                    ),
                                  ],
                                ),
                                const Divider(),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Quantité restante :'),
                                    Text('${lot.quantite} unité(s)',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: lot.quantite == 0 ? AppTheme.error : AppTheme.textPrimary)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Date d\'expiration :'),
                                    Text(
                                        lot.dateExpiration != null
                                            ? AppUtils.formatDate(lot.dateExpiration!)
                                            : 'N/A',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: isExpired ? AppTheme.error : AppTheme.textPrimary)),
                                  ],
                                ),
                                if (lot.fournisseur != null && lot.fournisseur!.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text('Fournisseur :'),
                                      Text(lot.fournisseur!, style: const TextStyle(fontWeight: FontWeight.w500)),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 16),
                                // Activer/Désactiver Toggle Button
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: () async {
                                      final ok = await ref.read(lotsProvider.notifier).toggleLotStatus(lot.id, lot.actif);
                                      if (ok && context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(lot.actif ? 'Lot désactivé' : 'Lot réactivé'),
                                            backgroundColor: AppTheme.success,
                                          ),
                                        );
                                      }
                                    },
                                    icon: Icon(lot.actif ? Icons.block : Icons.check_circle_outline,
                                        color: lot.actif ? AppTheme.warning : AppTheme.success),
                                    label: Text(lot.actif ? 'Désactiver le lot' : 'Réactiver le lot',
                                        style: TextStyle(color: lot.actif ? AppTheme.warning : AppTheme.success)),
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(color: lot.actif ? AppTheme.warning : AppTheme.success),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
