import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../data/models/commande_model.dart';
import '../../../../core/config/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';

class PharmaCommandesScreen extends StatefulWidget {
  const PharmaCommandesScreen({super.key});

  @override
  State<PharmaCommandesScreen> createState() => _PharmaCommandesScreenState();
}

class _PharmaCommandesScreenState extends State<PharmaCommandesScreen> {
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
          _commandes = data.map((e) => Commande.fromJson(e)).toList();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updateStatut(String id, String action) async {
    try {
      await _api.patch('/commandes/$id/statut', data: {'action': action});
      _loadCommandes();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erreur lors de la mise à jour'), backgroundColor: AppTheme.errorColor));
      }
    }
  }

  Color _getBadgeColor(String statut) {
    switch (statut) {
      case 'brouillon': return AppTheme.textSecondary;
      case 'envoye': return AppTheme.warningColor;
      case 'encaisse': return AppTheme.successColor;
      case 'annule': return AppTheme.errorColor;
      default: return AppTheme.primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes Commandes')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _commandes.isEmpty
              ? const Center(child: Text('Aucune commande trouvée'))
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
                                Text(cmd.reference, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: _getBadgeColor(cmd.statut).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                  child: Text(
                                    cmd.statut.toUpperCase(),
                                    style: TextStyle(color: _getBadgeColor(cmd.statut), fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (cmd.patientNom != null && cmd.patientNom!.isNotEmpty)
                              Text('Patient: ${cmd.patientNom}', style: const TextStyle(color: AppTheme.textSecondary)),
                            Text('Montant: ${cmd.total} F', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor, fontSize: 16)),
                            Text(cmd.createdAt != null ? DateFormat('dd/MM/yyyy HH:mm').format(cmd.createdAt!) : '', style: const TextStyle(fontSize: 12)),
                            const Divider(),
                            if (cmd.statut == 'brouillon')
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    icon: const Icon(LucideIcons.xCircle, color: AppTheme.errorColor),
                                    label: const Text('Annuler', style: TextStyle(color: AppTheme.errorColor)),
                                    onPressed: () => _updateStatut(cmd.id, 'cancel'),
                                  ),
                                  ElevatedButton.icon(
                                    icon: const Icon(LucideIcons.send),
                                    label: const Text('Envoyer en caisse'),
                                    onPressed: () => _updateStatut(cmd.id, 'send'),
                                  ),
                                ],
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
