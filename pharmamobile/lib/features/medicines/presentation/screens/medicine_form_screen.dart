import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/repositories/medicines_provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';


class MedicineFormScreen extends ConsumerStatefulWidget {
  final String? medicineId;

  const MedicineFormScreen({super.key, this.medicineId});

  @override
  ConsumerState<MedicineFormScreen> createState() => _MedicineFormScreenState();
}

class _MedicineFormScreenState extends ConsumerState<MedicineFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _dciCtrl = TextEditingController();
  final _dosageCtrl = TextEditingController();
  final _categorieCtrl = TextEditingController();
  final _prixVenteCtrl = TextEditingController();
  final _prixAchatCtrl = TextEditingController();
  final _seuilCtrl = TextEditingController();
  String _forme = AppConstants.medicineFormes.first;
  bool _isSubmitting = false;

  bool get isEditing => widget.medicineId != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) _loadMedicine();
  }

  void _loadMedicine() {
    final medicine = ref
        .read(medicinesProvider)
        .medicines
        .where((m) => m.id == widget.medicineId)
        .firstOrNull;

    if (medicine != null) {
      _nomCtrl.text = medicine.nom;
      _dciCtrl.text = medicine.dci ?? '';
      _dosageCtrl.text = medicine.dosage ?? '';
      _categorieCtrl.text = medicine.categorie ?? '';
      _prixVenteCtrl.text = medicine.prixVente.toString();
      _prixAchatCtrl.text = medicine.prixAchat.toString();
      _seuilCtrl.text = medicine.seuilAlerte.toString();
      _forme = medicine.forme;
    }
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _dciCtrl.dispose();
    _dosageCtrl.dispose();
    _categorieCtrl.dispose();
    _prixVenteCtrl.dispose();
    _prixAchatCtrl.dispose();
    _seuilCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final data = {
      'nom': _nomCtrl.text.trim(),
      'dci': _dciCtrl.text.trim().isEmpty ? null : _dciCtrl.text.trim(),
      'forme': _forme,
      'dosage': _dosageCtrl.text.trim().isEmpty ? null : _dosageCtrl.text.trim(),
      'categorie': _categorieCtrl.text.trim().isEmpty
          ? null
          : _categorieCtrl.text.trim(),
      'prixVente': double.tryParse(_prixVenteCtrl.text) ?? 0,
      'prixAchat': double.tryParse(_prixAchatCtrl.text) ?? 0,
      'seuilAlerte': int.tryParse(_seuilCtrl.text) ?? 5,
    };

    bool success;
    if (isEditing) {
      success = await ref
          .read(medicinesProvider.notifier)
          .update(widget.medicineId!, data);
    } else {
      success = await ref.read(medicinesProvider.notifier).create(data);
    }

    setState(() => _isSubmitting = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing
              ? 'Médicament mis à jour avec succès'
              : 'Médicament ajouté avec succès'),
          backgroundColor: AppTheme.success,
        ),
      );
      context.pop();
    } else if (mounted) {
      final error = ref.read(medicinesProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Erreur'), backgroundColor: AppTheme.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier le médicament' : 'Nouveau médicament'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle(title: 'Identification'),
              const SizedBox(height: 12),
              AppTextField(
                controller: _nomCtrl,
                label: 'Nom commercial *',
                hint: 'Ex: Doliprane',
                prefixIcon: Icons.medication_outlined,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Nom requis' : null,
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _dciCtrl,
                label: 'DCI (Dénomination Commune)',
                hint: 'Ex: Paracétamol',
                prefixIcon: Icons.science_outlined,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _forme,
                decoration: const InputDecoration(
                  labelText: 'Forme pharmaceutique *',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: AppConstants.medicineFormes
                    .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                    .toList(),
                onChanged: (v) => setState(() => _forme = v!),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _dosageCtrl,
                      label: 'Dosage',
                      hint: 'Ex: 500mg',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      controller: _categorieCtrl,
                      label: 'Catégorie',
                      hint: 'Ex: Analgésique',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const _SectionTitle(title: 'Prix & Stock'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _prixVenteCtrl,
                      label: 'Prix de vente (FCFA) *',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Requis' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      controller: _prixAchatCtrl,
                      label: 'Prix d\'achat (FCFA) *',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Requis' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _seuilCtrl,
                label: 'Seuil d\'alerte stock',
                hint: 'Ex: 10',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                prefixIcon: Icons.warning_amber_outlined,
              ),
              const SizedBox(height: 32),
              AppButton(
                label: isEditing ? 'Mettre à jour' : 'Enregistrer',
                isLoading: _isSubmitting,
                onPressed: _isSubmitting ? null : _submit,
                icon: isEditing ? Icons.save_outlined : Icons.add,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 4, height: 20,
            decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
