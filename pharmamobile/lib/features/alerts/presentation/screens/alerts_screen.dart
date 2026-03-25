import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/alerts_repository.dart';
import '../../data/models/alert_model.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/app_drawer.dart';

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(alertsProvider);

    final stockAlerts = state.alerts.where((a) => a.isStockBas).toList();
    final expirationAlerts = state.alerts.where((a) => a.isExpiration).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
            'Alertes${state.unreadCount > 0 ? ' (${state.unreadCount})' : ''}'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: [
            Tab(text: 'Toutes (${state.alerts.length})'),
            Tab(text: 'Stock bas (${stockAlerts.length})'),
            Tab(text: 'Expiration (${expirationAlerts.length})'),
          ],
        ),
      ),
      drawer: const AppDrawer(),
      body: state.isLoading
          ? const AppLoading()
          : state.error != null
              ? AppErrorWidget(
                  message: state.error!,
                  onRetry: () => ref.read(alertsProvider.notifier).load())
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _AlertsList(alerts: state.alerts),
                    _AlertsList(alerts: stockAlerts),
                    _AlertsList(alerts: expirationAlerts),
                  ],
                ),
    );
  }
}

class _AlertsList extends ConsumerWidget {
  final List<AlertModel> alerts;
  const _AlertsList({required this.alerts});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (alerts.isEmpty) {
      return const EmptyState(
        icon: Icons.notifications_none_outlined,
        title: 'Aucune alerte',
        subtitle: 'Tout va bien pour le moment !',
      );
    }
    return RefreshIndicator(
      onRefresh: () => ref.read(alertsProvider.notifier).load(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: alerts.length,
        itemBuilder: (_, i) {
          final alert = alerts[i];
          final isStock = alert.isStockBas;
          final color = isStock ? AppTheme.warning : AppTheme.error;
          final icon = isStock
              ? Icons.inventory_2_outlined
              : Icons.event_busy_outlined;

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: alert.lu ? null : color.withValues(alpha: 0.04),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color),
              ),
              title: Text(
                alert.medicineNom ?? 'Médicament',
                style: TextStyle(
                    fontWeight:
                        alert.lu ? FontWeight.w500 : FontWeight.w700),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isStock
                        ? 'Stock bas — ${alert.valeur} unité(s) restante(s)'
                        : 'Expiration — ${AppUtils.formatDate(alert.valeur?.toString())}',
                    style: TextStyle(color: color, fontSize: 13),
                  ),
                  Text(AppUtils.formatDateTime(alert.createdAt),
                      style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary)),
                ],
              ),
              trailing: !alert.lu
                  ? IconButton(
                      icon: const Icon(Icons.check_circle_outline,
                          color: AppTheme.success),
                      tooltip: 'Marquer comme lu',
                      onPressed: () => ref
                          .read(alertsProvider.notifier)
                          .markAsRead(alert.id),
                    )
                  : const Icon(Icons.check_circle,
                      color: AppTheme.success, size: 20),
              isThreeLine: true,
            ),
          );
        },
      ),
    );
  }
}
