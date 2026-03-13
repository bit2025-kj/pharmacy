import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../data/models/medicine_model.dart';
import '../../../../core/config/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

class PharmaOrdonnanceScreen extends StatefulWidget {
  const PharmaOrdonnanceScreen({super.key});

  @override
  State<PharmaOrdonnanceScreen> createState() => _PharmaOrdonnanceScreenState();
}

class _PharmaOrdonnanceScreenState extends State<PharmaOrdonnanceScreen> {
  final _api = ApiClient().dio;
  List<Medicine> _searchResults = [];
  final List<Map<String, dynamic>> _cart = [];
  bool _searching = false;
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _patientCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();
  bool _submitting = false;

  Future<void> _searchMedicines(String query) async {
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() => _searching = true);
    try {
      final res = await _api.get('/medicines', queryParameters: {'search': query, 'limit': 10});
      setState(() {
        _searchResults = (res.data['data'] as List).map((e) => Medicine.fromJson(e)).toList();
      });
    } catch (_) {} finally {
      setState(() => _searching = false);
    }
  }

  void _addToCart(Medicine med) {
    setState(() {
      final existing = _cart.indexWhere((item) => item['medicineId'] == med.id);
      if (existing >= 0) {
        _cart[existing]['quantite']++;
      } else {
        _cart.add({
          'medicineId': med.id,
          'nom': med.nom,
          'forme': med.forme,
          'prix': med.prixVente,
          'quantite': 1,
        });
      }
      _searchResults.clear();
      _searchCtrl.clear();
    });
  }

  Future<void> _submitCommande() async {
    if (_cart.isEmpty) return;
    setState(() => _submitting = true);
    try {
      final items = _cart.map((item) => {
        'medicineId': item['medicineId'],
        'quantite': item['quantite']
      }).toList();

      await _api.post('/commandes', data: {
        'patientNom': _patientCtrl.text,
        'notes': _notesCtrl.text,
        'items': items,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ordonnance sauvegardée (Brouillon)'), backgroundColor: AppTheme.successColor));
        setState(() {
          _cart.clear();
          _patientCtrl.clear();
          _notesCtrl.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erreur lors de la sauvegarde'), backgroundColor: AppTheme.errorColor));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    num total = _cart.fold(0, (sum, item) => sum + (item['prix'] * item['quantite']));

    return Scaffold(
      appBar: AppBar(title: const Text('Saisir une ordonnance')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _patientCtrl,
              decoration: const InputDecoration(labelText: 'Nom du patient (Optionnel)', prefixIcon: Icon(LucideIcons.user)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(labelText: 'Notes', prefixIcon: Icon(LucideIcons.fileText)),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            const Text('Ajouter des médicaments', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Rechercher un médicament...',
                prefixIcon: const Icon(LucideIcons.search),
                suffixIcon: _searching ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2)) : null,
              ),
              onChanged: _searchMedicines,
            ),
            if (_searchResults.isNotEmpty)
              Container(
                constraints: const BoxConstraints(maxHeight: 200),
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.borderLight),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _searchResults.length,
                  itemBuilder: (context, i) {
                    final med = _searchResults[i];
                    return ListTile(
                      title: Text(med.nom),
                      subtitle: Text('${med.forme} - ${med.prixVente} F'),
                      trailing: IconButton(icon: const Icon(LucideIcons.plusCircle, color: AppTheme.primaryColor), onPressed: () => _addToCart(med)),
                    );
                  },
                ),
              ),
            const SizedBox(height: 24),
            const Text('Panier', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            if (_cart.isEmpty)
               Container(
                padding: EdgeInsets.all(32),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: AppTheme.primaryLight, borderRadius: BorderRadius.all(Radius.circular(12))),
                child: Text('Le panier est vide', style: TextStyle(color: AppTheme.primaryColor)),
              )
            else
              ..._cart.asMap().entries.map((e) {
                final idx = e.key;
                final item = e.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(item['nom']),
                    subtitle: Text('${item['prix']} F x ${item['quantite']}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${item['prix'] * item['quantite']} F', style: const TextStyle(fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: const Icon(LucideIcons.trash2, color: AppTheme.errorColor, size: 20),
                          onPressed: () => setState(() => _cart.removeAt(idx)),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            if (_cart.isNotEmpty) ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('$total F', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: _submitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(LucideIcons.save),
                label: Text(_submitting ? 'Enregistrement...' : 'Enregistrer le brouillon'),
                onPressed: _submitting ? null : _submitCommande,
              )
            ]
          ],
        ),
      ),
    );
  }
}
