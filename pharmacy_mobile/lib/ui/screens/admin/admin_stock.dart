import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../data/models/lot_model.dart';
import '../../../../core/config/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';

class AdminStockScreen extends StatefulWidget {
  const AdminStockScreen({super.key});

  @override
  State<AdminStockScreen> createState() => _AdminStockScreenState();
}

class _AdminStockScreenState extends State<AdminStockScreen> {
  final _api = ApiClient().dio;
  bool _loading = true;
  List<Lot> _lots = [];

  @override
  void initState() {
    super.initState();
    _loadLots();
  }

  Future<void> _loadLots() async {
    setState(() => _loading = true);
    try {
      final res = await _api.get('/lots', queryParameters: {'limit': 50});
      final List data = res.data['data'];
      if (mounted) {
        setState(() {
          _lots = data.map((e) => Lot.fromJson(e)).toList();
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
        title: const Text('Lots et Stock'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.plus),
            onPressed: () {
              // TODO: Navigate to add new lot
            },
          )
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _lots.isEmpty
              ? const Center(child: Text('Aucun lot trouvé'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _lots.length,
                  itemBuilder: (context, i) {
                    final lot = _lots[i];
                    final isExpired = lot.dateExpiration.isBefore(DateTime.now());
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    lot.nomMedicament ?? 'Médicament Inconnu',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isExpired ? AppTheme.errorColor.withOpacity(0.1) : AppTheme.successColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    isExpired ? 'Expiré' : 'Actif',
                                    style: TextStyle(
                                      color: isExpired ? AppTheme.errorColor : AppTheme.successColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Lot: ${lot.numeroLot}', style: const TextStyle(color: AppTheme.textSecondary)),
                                Text('Qté: ${lot.quantite}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Exp: ${DateFormat('dd/MM/yyyy').format(lot.dateExpiration)}',
                              style: TextStyle(
                                color: isExpired ? AppTheme.errorColor : AppTheme.textSecondary,
                                fontWeight: isExpired ? FontWeight.bold : FontWeight.normal,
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
