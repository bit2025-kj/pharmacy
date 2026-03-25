import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/providers/report_provider.dart';
import '../../../../shared/widgets/app_drawer.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(reportProvider.notifier).loadAll());
  }

  Future<void> _downloadReport(Future<String> Function() urlFunc) async {
    try {
      final url = await urlFunc();
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Impossible d\'ouvrir le lien de téléchargement')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reportState = ref.watch(reportProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapports & Statistiques'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(reportProvider.notifier).loadAll(),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: reportState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : reportState.error != null
              ? Center(child: Text(reportState.error!, style: const TextStyle(color: AppTheme.error)))
              : RefreshIndicator(
                  onRefresh: () => ref.read(reportProvider.notifier).loadAll(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (reportState.monthlyReport != null)
                          _buildMonthlyReportCard(reportState.monthlyReport!),
                        
                        const SizedBox(height: 24),
                        
                        if (reportState.stockReport != null)
                          _buildStockReportCard(reportState.stockReport!),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildMonthlyReportCard(dynamic report) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.calendar_month, color: AppTheme.primary),
                    SizedBox(width: 8),
                    Text('Rapport Mensuel', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.download, color: AppTheme.primary),
                  tooltip: 'Télécharger PDF',
                  onPressed: () => _downloadReport(
                      () => ref.read(reportProvider.notifier).getMonthlyReportUrl()),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Mois concerné:'),
                Text(report.mois, style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total des Ventes:'),
                Text('${report.totalVentes}', style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Chiffre d\'Affaires:'),
                Text(AppUtils.formatCurrency(report.totalCA), 
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.success, fontSize: 16)),
              ],
            ),
            if (report.topMedicaments.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Top 3 Médicaments vendus', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...report.topMedicaments.take(3).map((m) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(m['nom'] ?? 'Inconnu', maxLines: 1, overflow: TextOverflow.ellipsis)),
                    Text('Qté: ${m['qte'] ?? m['totalQuantite'] ?? 0}'),
                  ],
                ),
              )),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildStockReportCard(dynamic report) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.inventory, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('État des Stocks', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.download, color: Colors.blue),
                  tooltip: 'Télécharger Excel',
                  onPressed: () => _downloadReport(
                      () => ref.read(reportProvider.notifier).getStockReportUrl()),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Date de l\'état:'),
                Text(report.date, style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Médicaments:'),
                Text('${report.totalMedicaments}', style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Médicaments en Rupture:'),
                Text('${report.medicamentsEnRupture}', 
                    style: TextStyle(fontWeight: FontWeight.w600, color: report.medicamentsEnRupture > 0 ? AppTheme.error : AppTheme.success)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Lots Expirés:'),
                Text('${report.lotsExpires}', 
                    style: TextStyle(fontWeight: FontWeight.w600, color: report.lotsExpires > 0 ? AppTheme.warning : AppTheme.success)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Valeur Totale du Stock:'),
                Text(AppUtils.formatCurrency(report.valeurStock), 
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 16)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
