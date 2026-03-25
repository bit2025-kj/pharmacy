import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../sales/data/repositories/sales_provider.dart';
import '../../../medicines/data/repositories/medicines_provider.dart';
import '../../../alerts/data/repositories/alerts_repository.dart';
import '../../../commandes/data/repositories/commandes_repository.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/app_drawer.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final salesState = ref.watch(salesProvider);
    final medsState = ref.watch(medicinesProvider);
    final alertsState = ref.watch(alertsProvider);
    final commandesState = ref.watch(commandesProvider);


    final totalCA = salesState.sales
        .where((s) => s.statut == 'valide')
        .fold<double>(0, (sum, s) => sum + s.total);

    final ventesAujourdhui = salesState.sales.where((s) {
      if (s.createdAt == null) return false;
      final date = DateTime.tryParse(s.createdAt!);
      if (date == null) return false;
      final now = DateTime.now();
      return date.day == now.day &&
          date.month == now.month &&
          date.year == now.year;
    }).length;

    final lowStockCount =
        medsState.medicines.where((m) => m.isLowStock).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () => context.push('/alerts'),
              ),
              if (alertsState.unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                        color: AppTheme.error, shape: BoxShape.circle),
                    child: Text(
                      '${alertsState.unreadCount}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.read(salesProvider.notifier).load();
          ref.read(medicinesProvider.notifier).load();
          ref.read(alertsProvider.notifier).load();
          ref.read(commandesProvider.notifier).load();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primary, AppTheme.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Bonjour, ${user?.nom ?? ''} 👋',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18)),
                          const SizedBox(height: 4),
                          Text(
                            AppUtils.formatDateTimeFromDate(DateTime.now()),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.admin_panel_settings,
                          color: Colors.white, size: 28),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // KPI Cards
              SectionHeader(
                  title: 'Vue d\'ensemble',
                  actionLabel: 'Voir ventes',
                  onAction: () => context.push('/sales')),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
                children: [
                  StatCard(
                    title: "Chiffre d'affaires",
                    value: AppUtils.formatCurrency(totalCA),
                    icon: Icons.trending_up,
                    color: AppTheme.primary,
                  ),
                  StatCard(
                    title: 'Ventes aujourd\'hui',
                    value: '$ventesAujourdhui',
                    icon: Icons.point_of_sale,
                    color: AppTheme.success,
                  ),
                  StatCard(
                    title: 'Médicaments',
                    value: '${medsState.medicines.length}',
                    icon: Icons.medication,
                    color: Colors.blue,
                    onTap: () => context.push('/medicines'),
                  ),
                  StatCard(
                    title: 'Alertes actives',
                    value: '${alertsState.unreadCount}',
                    icon: Icons.warning_amber,
                    color: AppTheme.warning,
                    onTap: () => context.push('/alerts'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Commandes en attente
              if (commandesState.envoyees.isNotEmpty) ...[
                SectionHeader(
                    title:
                        'Commandes en attente (${commandesState.envoyees.length})',
                    actionLabel: 'Voir tout',
                    onAction: () => context.push('/commandes')),
                ...commandesState.envoyees.take(3).map((c) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppTheme.warning,
                          child: Icon(Icons.receipt_long,
                              color: Colors.white, size: 18),
                        ),
                        title: Text(c.reference,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600)),
                        subtitle: Text(c.patientNom ?? 'Patient'),
                        trailing: Text(
                          AppUtils.formatCurrency(c.total),
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary),
                        ),
                        onTap: () => context.push('/commandes'),
                      ),
                    )),
                const SizedBox(height: 20),
              ],

              // Low stock alert
              if (lowStockCount > 0) ...[
                SectionHeader(
                    title: 'Stock critique ($lowStockCount)',
                    actionLabel: 'Voir tout',
                    onAction: () => context.push('/medicines')),
                ...medsState.medicines
                    .where((m) => m.isLowStock)
                    .take(3)
                    .map((m) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: m.isOutOfStock
                                  ? AppTheme.error.withValues(alpha: 0.15)
                                  : AppTheme.warning.withValues(alpha: 0.15),
                              child: Icon(Icons.medication,
                                  color: m.isOutOfStock
                                      ? AppTheme.error
                                      : AppTheme.warning),
                            ),
                            title: Text(m.nom,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            subtitle: Text(m.isOutOfStock
                                ? 'Rupture de stock'
                                : 'Stock: ${m.stockTotal} / Seuil: ${m.seuilAlerte}'),
                            trailing: StatusChip(
                                status: m.isOutOfStock
                                    ? 'annule'
                                    : 'brouillon'),
                            onTap: () =>
                                context.push('/medicines/${m.id}'),
                          ),
                        )),
                const SizedBox(height: 20),
              ],

              // Sales chart (last 7 days)
              const SectionHeader(title: 'Activité des ventes'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _SalesChart(sales: salesState.sales),
                ),
              ),
              const SizedBox(height: 20),

              // Quick actions
              const SectionHeader(title: 'Actions rapides'),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.2,
                children: [
                  _QuickAction(
                    icon: Icons.add_circle_outline,
                    label: 'Nouvelle vente',
                    color: AppTheme.primary,
                    onTap: () => context.push('/sales/new'),
                  ),
                  _QuickAction(
                    icon: Icons.medication_outlined,
                    label: 'Ajouter médicament',
                    color: Colors.blue,
                    onTap: () => context.push('/medicines/new'),
                  ),
                  _QuickAction(
                    icon: Icons.people_outline,
                    label: 'Utilisateurs',
                    color: Colors.purple,
                    onTap: () => context.push('/admin/users'),
                  ),
                  _QuickAction(
                    icon: Icons.receipt_long_outlined,
                    label: 'Commandes',
                    color: AppTheme.warning,
                    onTap: () => context.push('/commandes'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _SalesChart extends StatelessWidget {
  final List sales;

  const _SalesChart({required this.sales});

  @override
  Widget build(BuildContext context) {
    // Build last 7 days data
    final now = DateTime.now();
    final Map<int, double> dailyTotals = {};
    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final total = sales.where((s) {
        if (s.createdAt == null || s.statut != 'valide') return false;
        final d = DateTime.tryParse(s.createdAt!);
        if (d == null) return false;
        return d.day == day.day &&
            d.month == day.month &&
            d.year == day.year;
      }).fold<double>(0, (sum, s) => sum + (s.total as double));
      dailyTotals[6 - i] = total;
    }

    final spots = dailyTotals.entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();

    if (spots.every((s) => s.y == 0)) {
      return const SizedBox(
        height: 100,
        child: Center(
          child: Text('Aucune vente cette semaine',
              style: TextStyle(color: AppTheme.textSecondary)),
        ),
      );
    }

    final days = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    final todayIdx = now.weekday - 1;

    return SizedBox(
      height: 160,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) => Text(
                  days[(todayIdx - 6 + v.toInt() + 7) % 7],
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary),
                ),
              ),
            ),
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppTheme.primary,
              barWidth: 2.5,
              belowBarData: BarAreaData(
                show: true,
                color: AppTheme.primary.withValues(alpha: 0.1),
              ),
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                  radius: 4,
                  color: AppTheme.primary,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 13),
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
