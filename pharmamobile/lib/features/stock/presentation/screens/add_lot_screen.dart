import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/providers/stock_provider.dart';
import '../../../medicines/data/repositories/medicines_provider.dart';

class AddLotScreen extends ConsumerStatefulWidget {
  const AddLotScreen({super.key});

  @override
  ConsumerState<AddLotScreen> createState() => _AddLotScreenState();
}

class _AddLotScreenState extends ConsumerState<AddLotScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedMedicineId;
  final _numeroLotCtrl = TextEditingController();
  final _quantiteCtrl = TextEditingController();
  DateTime? _dateExpiration;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _numeroLotCtrl.dispose();
    _quantiteCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedMedicineId == null || _dateExpiration == null) {
      if (_selectedMedicineId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez sélectionner un médicament'), backgroundColor: AppTheme.error),
        );
      }
      if (_dateExpiration == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez choisir une date d\'expiration'), backgroundColor: AppTheme.error),
        );
      }
      return;
    }

    setState(() => _isSubmitting = true);

    final data = {
      'medicineId': _selectedMedicineId,
      'numeroLot': _numeroLotCtrl.text.trim(),
      'quantite': int.tryParse(_quantiteCtrl.text.trim()) ?? 0,
      'dateExpiration': _dateExpiration!.toIso8601String(),
    };

    final success = await ref.read(stockProvider.notifier).addLot(data);
    
    setState(() => _isSubmitting = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lot ajouté avec succès'), backgroundColor: AppTheme.success),
      );
      context.pop();
    } else if (mounted) {
      final error = ref.read(stockProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Erreur lors de l\'ajout du lot'), backgroundColor: AppTheme.error),
      );
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2050),
    );
    if (date != null) {
      setState(() => _dateExpiration = date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final medicinesState = ref.watch(medicinesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Entrée de lot')),
      body: medicinesState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Médicament *',
                        prefixIcon: Icon(Icons.medication),
                      ),
                      initialValue: _selectedMedicineId,
                      items: medicinesState.medicines.map((m) {
                        return DropdownMenuItem(
                          value: m.id,
                          child: Text(
                            '${m.nom} (${m.forme})',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        );
                      }).toList(),
                      isExpanded: true,
                      onChanged: (val) => setState(() => _selectedMedicineId = val),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _numeroLotCtrl,
                      label: 'Numéro de lot *',
                      prefixIcon: Icons.numbers,
                      validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _quantiteCtrl,
                      label: 'Quantité *',
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.add_box,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Requis';
                        if (int.tryParse(v) == null) return 'Nombre invalide';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(_dateExpiration == null 
                          ? 'Date d\'expiration *' 
                          : 'Expiration: ${_dateExpiration!.toLocal().toString().split(' ')[0]}'),
                      leading: const Icon(Icons.event),
                      trailing: TextButton(
                        onPressed: _pickDate,
                        child: const Text('Choisir'),
                      ),
                    ),
                    const SizedBox(height: 32),
                    AppButton(
                      label: 'Enregistrer le lot',
                      isLoading: _isSubmitting,
                      onPressed: _isSubmitting ? null : _submit,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
