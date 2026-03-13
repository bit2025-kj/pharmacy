import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/config/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

class PharmaDashboardScreen extends StatefulWidget {
  const PharmaDashboardScreen({super.key});

  @override
  State<PharmaDashboardScreen> createState() => _PharmaDashboardScreenState();
}

class _PharmaDashboardScreenState extends State<PharmaDashboardScreen> {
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
      final res = await _api.get('/dashboard/stats'); // Pharmacien a accès à un sous-ensemble via la même route ou stat globale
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
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_stats == null) return const Center(child: Text('Erreur de chargement des statistiques'));

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard Pharmacien'), elevation: 0),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: "Ruptures de stock",
                    value: _stats!['ruptures']?.toString() ?? '0',
                    icon: LucideIcons.alertTriangle,
                    color: AppTheme.errorColor,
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
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({required String title, required String value, required IconData icon, required Color color}) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppTheme.borderLight)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(title, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w500))),
              ],
            ),
            const SizedBox(height: 12),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
          ],
        ),
      ),
    );
  }
}

