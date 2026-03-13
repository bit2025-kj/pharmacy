import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../data/models/sale_model.dart';
import '../../../../core/config/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';

class AdminSalesScreen extends StatefulWidget {
  const AdminSalesScreen({super.key});

  @override
  State<AdminSalesScreen> createState() => _AdminSalesScreenState();
}

class _AdminSalesScreenState extends State<AdminSalesScreen> {
  final _api = ApiClient().dio;
  bool _loading = true;
  List<Sale> _sales = [];

  @override
  void initState() {
    super.initState();
    _loadSales();
  }

  Future<void> _loadSales() async {
    setState(() => _loading = true);
    try {
      final res = await _api.get('/sales', queryParameters: {'limit': 50});
      final List data = res.data['data'];
      if (mounted) {
        setState(() {
          _sales = data.map((e) => Sale.fromJson(e)).toList();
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
        title: const Text('Historique des Ventes'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _sales.isEmpty
              ? const Center(child: Text('Aucune vente trouvée'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _sales.length,
                  itemBuilder: (context, i) {
                    final sale = _sales[i];
                    final isAnnule = sale.statut == 'annule';

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isAnnule ? AppTheme.errorColor.withOpacity(0.1) : AppTheme.primaryLight,
                          child: Icon(
                            isAnnule ? LucideIcons.xCircle : LucideIcons.checkCircle,
                            color: isAnnule ? AppTheme.errorColor : AppTheme.primaryColor,
                          ),
                        ),
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(sale.reference, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            Text('${sale.total} F', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              sale.createdAt != null ? DateFormat('dd/MM/yyyy HH:mm').format(sale.createdAt!) : '',
                              style: const TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 2),
                            Text('Caissier: ${sale.caissierName ?? 'N/A'}', style: const TextStyle(fontSize: 12)),
                            Text('${sale.items.length} article(s)', style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                        onTap: () {
                          // TODO: Show sale details
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
