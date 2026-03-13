import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../data/models/commande_model.dart';
import '../../../../core/config/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

class CaissierCommandesScreen extends StatefulWidget {
  const CaissierCommandesScreen({super.key});

  @override
  State<CaissierCommandesScreen> createState() => _CaissierCommandesScreenState();
}

class _CaissierCommandesScreenState extends State<CaissierCommandesScreen> {
  final _api = ApiClient().dio;
  bool _loading = true;
  List<Commande> _commandes = [];

  @override
  void initState() {
    super.initState();
    _loadCommandes();
  }

  Future<void> _loadCommandes() async {
    setState(() => _loading = true);
    try {
      final res = await _api.get('/commandes');
      final List data = res.data['data'];
      if (mounted) {
        setState(() {
          _commandes = data.map((e) => Commande.fromJson(e)).where((c) => c.statut == 'envoye').toList();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _encaisser(String id) async {
    try {
      await _api.patch('/commandes/$id/statut', data: {'action': 'encaisser'});
      _loadCommandes();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Encaissement réussi'), backgroundColor: AppTheme.successColor));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erreur lors de l\'encaissement'), backgroundColor: AppTheme.errorColor));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ordonnances Reçues')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _commandes.isEmpty
              ? const Center(child: Text('Aucune ordonnance en attente'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _commandes.length,
                  itemBuilder: (context, i) {
                    final cmd = _commandes[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${cmd.reference} - ${cmd.pharmacienName ?? 'Pharmacien'}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                Text('${cmd.total} F', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor, fontSize: 18)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (cmd.patientNom != null && cmd.patientNom!.isNotEmpty)
                              Text('Patient: ${cmd.patientNom}', style: const TextStyle(color: AppTheme.textSecondary)),
                            const Divider(),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton.icon(
                                icon: const Icon(LucideIcons.checkCircle),
                                label: const Text('Encaisser'),
                                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successColor),
                                onPressed: () => _encaisser(cmd.id),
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
