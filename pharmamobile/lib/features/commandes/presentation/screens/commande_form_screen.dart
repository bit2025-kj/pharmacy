import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/repositories/commandes_repository.dart';
import '../../../medicines/data/models/medicine_model.dart';
import '../../../medicines/data/repositories/medicines_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../shared/widgets/app_button.dart';

class _CartItem {
  final MedicineModel medicine;
  int quantite = 1;

  _CartItem({required this.medicine});
}

class CommandeFormScreen extends ConsumerStatefulWidget {
  final String? commandeId;

  const CommandeFormScreen({super.key, this.commandeId});

  @override
  ConsumerState<CommandeFormScreen> createState() =>
      _CommandeFormScreenState();
}

class _CommandeFormScreenState extends ConsumerState<CommandeFormScreen> {
  final _patientNomCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  final List<_CartItem> _items = [];
  bool _isSubmitting = false;

  bool get isEditing => widget.commandeId != null;

  double get _total =>
      _items.fold(0, (s, i) => s + i.medicine.prixVente * i.quantite);

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final commandes = ref.read(commandesProvider).commandes;
        final commande = commandes
            .where((c) => c.id == widget.commandeId)
            .firstOrNull;
        if (commande != null) {
          _patientNomCtrl.text = commande.patientNom ?? '';
          final medicines = ref.read(medicinesProvider).medicines;
          setState(() {
            for (final item in commande.items) {
              final med = medicines
                  .where((m) => m.id == item.medicineId)
                  .firstOrNull;
              if (med != null) {
                _items.add(_CartItem(medicine: med)..quantite = item.quantite);
              }
            }
          });
        }
      });
    }
  }

  void _addItem(MedicineModel m) {
    setState(() {
      final existing =
          _items.where((i) => i.medicine.id == m.id).firstOrNull;
      if (existing != null) {
        existing.quantite++;
      } else {
        _items.add(_CartItem(medicine: m));
      }
    });
    _searchCtrl.clear();
  }

  Future<void> _submit() async {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ajoutez au moins un médicament')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final data = {
      'patientNom': _patientNomCtrl.text.trim().isEmpty
          ? null
          : _patientNomCtrl.text.trim(),
      'items': _items
          .map((i) =>
              {'medicineId': i.medicine.id, 'quantite': i.quantite})
          .toList(),
    };

    bool success;
    if (isEditing) {
      success = await ref
          .read(commandesProvider.notifier)
          .update(widget.commandeId!, data);
    } else {
      success = await ref.read(commandesProvider.notifier).create(data);
    }

    setState(() => _isSubmitting = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing
              ? 'Commande mise à jour'
              : 'Commande créée avec succès'),
          backgroundColor: AppTheme.success,
        ),
      );
      context.pop();
    }
  }

  @override
  void dispose() {
    _patientNomCtrl.dispose();
    _searchCtrl.dispose();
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
            .take(6)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier commande' : 'Nouvelle commande'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _patientNomCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nom du patient (optionnel)',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Search
                  TextField(
                    controller: _searchCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Rechercher un médicament...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),

                  if (filtered.isNotEmpty)
                    Container(
                      constraints: const BoxConstraints(maxHeight: 200),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 8)
                        ],
                      ),
                      child: ListView(
                        shrinkWrap: true,
                        children: filtered
                            .map((m) => ListTile(
                                  dense: true,
                                  title: Text(m.nom),
                                  subtitle: Text(AppUtils.formatCurrency(
                                      m.prixVente)),
                                  onTap: () => _addItem(m),
                                ))
                            .toList(),
                      ),
                    ),

                  const SizedBox(height: 16),
                  if (_items.isNotEmpty) ...[
                    Text('Articles ajoutés',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    ..._items.asMap().entries.map((e) {
                      final idx = e.key;
                      final item = e.value;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 6),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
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
                                    _items.removeAt(idx);
                                  }
                                }),
                              ),
                              Text('${item.quantite}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline,
                                    color: AppTheme.primary, size: 20),
                                onPressed: () =>
                                    setState(() => item.quantite++),
                              ),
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
                            style:
                                TextStyle(fontWeight: FontWeight.w600)),
                        Text(
                          AppUtils.formatCurrency(_total),
                          style: const TextStyle(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: AppButton(
              label: isEditing ? 'Mettre à jour' : 'Créer la commande',
              isLoading: _isSubmitting,
              onPressed: _isSubmitting ? null : _submit,
              icon: Icons.save_outlined,
            ),
          ),
        ],
      ),
    );
  }
}
