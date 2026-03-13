// Fichier mutualisé ou clone adapté : Nouvelle Vente (Directe)
// Pour la concision, nous ferons appel aux composants existants ou on simule la logique.
import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../data/models/medicine_model.dart';
import '../../../../core/config/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

class CaissierVenteScreen extends StatefulWidget {
  const CaissierVenteScreen({super.key});

  @override
  State<CaissierVenteScreen> createState() => _CaissierVenteScreenState();
}

class _CaissierVenteScreenState extends State<CaissierVenteScreen> {
  final _api = ApiClient().dio;
  List<Medicine> _searchResults = [];
  final List<Map<String, dynamic>> _cart = [];
  bool _searching = false;
  final TextEditingController _searchCtrl = TextEditingController();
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
          'medicineId': med.id, 'nom': med.nom, 'prixUnitaire': med.prixVente, 'quantite': 1, 'stock': med.quantiteTotale
        });
      }
      _searchResults.clear();
      _searchCtrl.clear();
    });
  }

  Future<void> _processSale() async {
    if (_cart.isEmpty) return;
    setState(() => _submitting = true);
    try {
      final items = _cart.map((item) => {
        'medicineId': item['medicineId'],
        'quantite': item['quantite'],
        'prixUnitaire': item['prixUnitaire'],
        'sousTotal': item['prixUnitaire'] * item['quantite']
      }).toList();

      await _api.post('/sales', data: {
        'items': items,
        'modePaiement': 'especes'
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vente validée'), backgroundColor: AppTheme.successColor));
        setState(() => _cart.clear());
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erreur lors de la vente'), backgroundColor: AppTheme.errorColor));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    num total = _cart.fold(0, (s, i) => s + (i['prixUnitaire'] * i['quantite']));

    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle Vente Directe')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Rechercher un médicament...',
                prefixIcon: const Icon(LucideIcons.search),
                suffixIcon: _searching ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2)) : null,
              ),
              onChanged: _searchMedicines,
            ),
          ),
          if (_searchResults.isNotEmpty)
            Expanded(
              flex: 1,
              child: ListView.builder(
                itemCount: _searchResults.length,
                itemBuilder: (context, i) {
                  final med = _searchResults[i];
                  return ListTile(
                    title: Text(med.nom),
                    subtitle: Text('Stock: ${med.quantiteTotale} | ${med.prixVente} F'),
                    trailing: IconButton(icon: const Icon(LucideIcons.plusCircle, color: AppTheme.primaryColor), onPressed: () => _addToCart(med)),
                  );
                },
              ),
            ),
          Expanded(
            flex: 2,
            child: Container(
              color: AppTheme.backgroundColor,
              child: Column(
                children: [
                  const Padding(padding: EdgeInsets.all(16), child: Align(alignment: Alignment.centerLeft, child: Text('Panier', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)))),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _cart.length,
                      itemBuilder: (c, i) {
                        final item = _cart[i];
                        return ListTile(
                          title: Text(item['nom']),
                          subtitle: Text('${item['prixUnitaire']} F x ${item['quantite']}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('${item['prixUnitaire'] * item['quantite']} F', style: const TextStyle(fontWeight: FontWeight.bold)),
                              IconButton(
                                icon: const Icon(LucideIcons.trash2, color: AppTheme.errorColor),
                                onPressed: () => setState(() => _cart.removeAt(i)),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: AppTheme.borderLight)),
                    ),
                    child: SafeArea(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('Total à Payer', style: TextStyle(color: AppTheme.textSecondary)),
                              Text('$total F', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                            ],
                          ),
                          ElevatedButton.icon(
                            icon: _submitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white)) : const Icon(LucideIcons.check),
                            label: Text(_submitting ? 'Validation...' : 'Encaisser'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.successColor,
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                            ),
                            onPressed: _cart.isEmpty || _submitting ? null : _processSale,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
