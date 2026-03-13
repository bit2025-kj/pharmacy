import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/config/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _api = ApiClient().dio;
  bool _loading = true;
  Map<String, dynamic>? _stats;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final res = await _api.get('/dashboard/stats');
      if (mounted) {
        setState(() {
          _stats = res.data['data'];
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_stats == null) {
      return const Center(child: Text('Erreur de chargement des statistiques'));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord Admin'),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildStatCard(
              title: "Chiffre d'Affaires du Mois",
              value: "${_stats!['ca_mensuel']?.toString() ?? '0'} FCFA",
              icon: LucideIcons.trendingUp,
              color: AppTheme.successColor,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: "Médicaments",
                    value: _stats!['total_medicines']?.toString() ?? '0',
                    icon: LucideIcons.pill,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    title: "Ruptures",
                    value: _stats!['ruptures']?.toString() ?? '0',
                    icon: LucideIcons.alertTriangle,
                    color: AppTheme.errorColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: "Ventes/jr",
                    value: _stats!['ventes_jour']?.toString() ?? '0',
                    icon: LucideIcons.shoppingCart,
                    color: AppTheme.secondaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    title: "Alertes",
                    value: _stats!['alertes_actives']?.toString() ?? '0',
                    icon: LucideIcons.bell,
                    color: AppTheme.warningColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              "Activité Récente",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 12),
            ...(_stats!['activites_recentes'] as List? ?? []).map((act) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppTheme.primaryLight,
                  child: Icon(LucideIcons.activity, color: AppTheme.primaryColor, size: 20),
                ),
                title: Text(act['action'] ?? ''),
                subtitle: Text(act['utilisateurRef']?['nom'] ?? 'Système'),
                trailing: Text(
                  act['createdAt'] != null 
                    ? act['createdAt'].toString().substring(11, 16) 
                    : '',
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({required String title, required String value, required IconData icon, required Color color}) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.borderLight),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
