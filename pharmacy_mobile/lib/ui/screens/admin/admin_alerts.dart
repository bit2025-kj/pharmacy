import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../data/models/alert_model.dart';
import '../../../../core/config/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';

class AdminAlertsScreen extends StatefulWidget {
  const AdminAlertsScreen({super.key});

  @override
  State<AdminAlertsScreen> createState() => _AdminAlertsScreenState();
}

class _AdminAlertsScreenState extends State<AdminAlertsScreen> {
  final _api = ApiClient().dio;
  bool _loading = true;
  List<Alert> _alerts = [];

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    setState(() => _loading = true);
    try {
      final res = await _api.get('/alerts', queryParameters: {'limit': 50});
      final List data = res.data['data'];
      if (mounted) {
        setState(() {
          _alerts = data.map((e) => Alert.fromJson(e)).toList();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _markAsRead(String alertId) async {
    try {
      await _api.patch('/alerts/$alertId/lu');
      _loadAlerts(); // Recharger après MAJ
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertes'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _alerts.isEmpty
              ? const Center(child: Text('Aucune alerte pour le moment'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _alerts.length,
                  itemBuilder: (context, i) {
                    final alert = _alerts[i];
                    final isExpiration = alert.type == 'expiration';
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isExpiration ? AppTheme.errorColor.withOpacity(0.1) : AppTheme.warningColor.withOpacity(0.1),
                          child: Icon(
                            isExpiration ? LucideIcons.calendarX : LucideIcons.alertTriangle,
                            color: isExpiration ? AppTheme.errorColor : AppTheme.warningColor,
                          ),
                        ),
                        title: Text(
                          alert.nomMedicament ?? 'Médicament Inconnu',
                          style: TextStyle(
                            fontWeight: alert.lu ? FontWeight.normal : FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(alert.message ?? (isExpiration ? 'Lot expiré' : 'Stock faible')),
                            const SizedBox(height: 4),
                            Text(
                              alert.createdAt != null ? DateFormat('dd/MM/yyyy HH:mm').format(alert.createdAt!) : '',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        trailing: alert.lu 
                          ? null 
                          : IconButton(
                              icon: const Icon(LucideIcons.check),
                              onPressed: () => _markAsRead(alert.id),
                            ),
                      ),
                    );
                  },
                ),
    );
  }
}
