import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/repositories/commandes_repository.dart';
import '../../../medicines/data/models/medicine_model.dart';
import '../../../medicines/data/repositories/medicines_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/common_widgets.dart';

class _CartItem {
  final MedicineModel medicine;
  int quantite;
  _CartItem({required this.medicine, this.quantite = 1});
  double get total => medicine.prixVente * quantite;
}

class OrdonnanceScreen extends ConsumerStatefulWidget {
  const OrdonnanceScreen({super.key});

  @override
  ConsumerState<OrdonnanceScreen> createState() => _OrdonnanceScreenState();
}

class _OrdonnanceScreenState extends ConsumerState<OrdonnanceScreen> {
  final _searchCtrl = TextEditingController();
  final _patientCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final List<_CartItem> _cart = [];
  bool _isSaving = false;
  bool _isSending = false;

  double get _total => _cart.fold(0, (s, i) => s + i.total);

  void _addToCart(MedicineModel m) {
    if (m.isOutOfStock) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Stock insuffisant'), backgroundColor: AppTheme.error));
      return;
    }
    setState(() {
      final existing = _cart.where((c) => c.medicine.id == m.id).firstOrNull;
      if (existing != null) {
        if (existing.quantite < m.stockTotal) existing.quantite++;
      } else {
        _cart.add(_CartItem(medicine: m));
      }
      _searchCtrl.clear();
    });
  }

  Map<String, dynamic> _buildPayload() => {
        if (_patientCtrl.text.trim().isNotEmpty) 'patientNom': _patientCtrl.text.trim(),
        if (_notesCtrl.text.trim().isNotEmpty) 'notes': _notesCtrl.text.trim(),
        'items': _cart.map((i) => {'medicineId': i.medicine.id, 'quantite': i.quantite}).toList(),
      };

  Future<void> _save() async {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ajoutez au moins un médicament')));
      return;
    }
    setState(() => _isSaving = true);
    final ok = await ref.read(commandesProvider.notifier).create(_buildPayload());
    setState(() => _isSaving = false);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Commande sauvegardée en brouillon'),
          backgroundColor: AppTheme.success));
      context.pop();
    }
  }

  Future<void> _send() async {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ajoutez au moins un médicament')));
      return;
    }
    setState(() => _isSending = true);
    final ok = await ref.read(commandesProvider.notifier).create(_buildPayload());
    if (ok) {
      // Get the newly created commande id and send it
      final commandes = ref.read(commandesProvider).commandes;
      if (commandes.isNotEmpty) {
        final last = commandes.first;
        await ref.read(commandesProvider.notifier).send(last.id);
      }
    }
    setState(() => _isSending = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Commande envoyée au caissier !'),
          backgroundColor: AppTheme.success));
      context.pop();
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _patientCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final medicines = ref.watch(medicinesProvider).medicines;
    final query = _searchCtrl.text.toLowerCase();
    final filtered = query.isEmpty
        ? <MedicineModel>[]
        : medicines
            .where((m) =>
                m.nom.toLowerCase().contains(query) ||
                (m.dci?.toLowerCase().contains(query) ?? false))
            .take(8)
            .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle ordonnance')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Patient name
                  TextField(
                    controller: _patientCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nom du patient (optionnel)',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Search
                  TextField(
                    controller: _searchCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Rechercher un médicament…',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),

                  // Dropdown results
                  if (filtered.isNotEmpty)
                    Container(
                      constraints: const BoxConstraints(maxHeight: 220),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 4))
                        ],
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final m = filtered[i];
                          return ListTile(
                            dense: true,
                            title: Text(m.nom,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            subtitle: Text(
                                '${m.forme} · ${AppUtils.formatCurrency(m.prixVente)} · Stock: ${m.stockTotal}'),
                            trailing: m.isOutOfStock
                                ? const Chip(
                                    label: Text('Rupture',
                                        style: TextStyle(
                                            color: AppTheme.error,
                                            fontSize: 11)),
                                  )
                                : null,
                            onTap: m.isOutOfStock ? null : () => _addToCart(m),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Cart
                  if (_cart.isEmpty)
                    const EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'Aucun médicament sélectionné',
                      subtitle: 'Recherchez et ajoutez des médicaments',
                    )
                  else ...[
                    Text('Articles',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    ..._cart.asMap().entries.map((e) {
                      final idx = e.key;
                      final item = e.value;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.medicine.nom,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    Text(
                                        AppUtils.formatCurrency(
                                            item.medicine.prixVente),
                                        style: const TextStyle(
                                            color: AppTheme.primary,
                                            fontSize: 12)),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline,
                                    color: AppTheme.error, size: 20),
                                onPressed: () => setState(() {
                                  if (item.quantite > 1) {
                                    item.quantite--;
                                  } else {
                                    _cart.removeAt(idx);
                                  }
                                }),
                              ),
                              Text('${item.quantite}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline,
                                    color: AppTheme.primary, size: 20),
                                onPressed: item.quantite >= item.medicine.stockTotal
                                    ? null
                                    : () => setState(() => item.quantite++),
                              ),
                              Text(AppUtils.formatCurrency(item.total),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13)),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total estimé:',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        Text(AppUtils.formatCurrency(_total),
                            style: const TextStyle(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notesCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Notes / instructions (optionnel)',
                        hintText: 'Ex: Prendre 3x/jour après repas…',
                        prefixIcon: Icon(Icons.notes_outlined),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Bottom action buttons
          if (_cart.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, -4))
                ],
              ),
              child: Column(
                children: [
                  AppButton(
                    label: 'Envoyer au caissier',
                    isLoading: _isSending,
                    onPressed: (_isSending || _isSaving) ? null : _send,
                    icon: Icons.send_outlined,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: (_isSaving || _isSending) ? null : _save,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.save_outlined),
                      label: const Text('Sauvegarder brouillon'),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
