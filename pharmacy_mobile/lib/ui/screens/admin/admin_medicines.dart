import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../data/models/medicine_model.dart';
import '../../../../core/config/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AdminMedicinesScreen extends StatefulWidget {
  const AdminMedicinesScreen({super.key});

  @override
  State<AdminMedicinesScreen> createState() => _AdminMedicinesScreenState();
}

class _AdminMedicinesScreenState extends State<AdminMedicinesScreen> {
  final _api = ApiClient().dio;
  bool _loading = true;
  List<Medicine> _medicines = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadMedicines();
  }

  Future<void> _loadMedicines() async {
    setState(() => _loading = true);
    try {
      final res = await _api.get('/medicines', queryParameters: {
        'search': _searchQuery,
        'limit': 50,
      });
      final List data = res.data['data'];
      if (mounted) {
        setState(() {
          _medicines = data.map((e) => Medicine.fromJson(e)).toList();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Médicaments'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.plus),
            onPressed: () {
              // TODO: Navigate to create new medicine
            },
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Rechercher un médicament (Nom, DCI...)',
                prefixIcon: Icon(LucideIcons.search),
              ),
              onChanged: (val) {
                _searchQuery = val;
                _loadMedicines();
              },
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _medicines.isEmpty
                    ? const Center(child: Text('Aucun médicament trouvé'))
                    : ListView.builder(
                        itemCount: _medicines.length,
                        itemBuilder: (context, i) {
                          final med = _medicines[i];
                          final isLowStock = med.quantiteTotale <= med.seuilAlerte;
                          
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isLowStock ? AppTheme.errorColor.withOpacity(0.1) : AppTheme.primaryLight,
                                child: Icon(LucideIcons.pill, color: isLowStock ? AppTheme.errorColor : AppTheme.primaryColor),
                              ),
                              title: Text(med.nom, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${med.forme} | ${med.dosage ?? ''}'),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('${med.prixVente} F', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                                  Text(
                                    'Stock: ${med.quantiteTotale}', 
                                    style: TextStyle(
                                      fontSize: 12, 
                                      color: isLowStock ? AppTheme.errorColor : AppTheme.textSecondary,
                                      fontWeight: isLowStock ? FontWeight.bold : FontWeight.normal
                                    )
                                  ),
                                ],
                              ),
                              onTap: () {
                                // TODO: Navigate to details
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
