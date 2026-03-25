import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../data/repositories/sales_provider.dart';
import '../../../medicines/data/models/medicine_model.dart';
import '../../../medicines/data/repositories/medicines_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/common_widgets.dart';

class CartItem {
  final MedicineModel medicine;
  int quantite;

  CartItem({required this.medicine, this.quantite = 1});

  double get total => medicine.prixVente * quantite;
}

class NewSaleScreen extends ConsumerStatefulWidget {
  const NewSaleScreen({super.key});

  @override
  ConsumerState<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends ConsumerState<NewSaleScreen> {
  final List<CartItem> _cart = [];
  final _searchCtrl = TextEditingController();
  String _modePaiement = 'especes';
  final _montantRecuCtrl = TextEditingController();
  bool _isSubmitting = false;
  bool _showScanner = false;

  double get _total =>
      _cart.fold(0, (sum, item) => sum + item.total);

  double get _monnaie {
    final recu = double.tryParse(_montantRecuCtrl.text) ?? 0;
    return recu > _total ? recu - _total : 0;
  }

  void _addToCart(MedicineModel medicine) {
    setState(() {
      final existing =
          _cart.where((c) => c.medicine.id == medicine.id).firstOrNull;
      if (existing != null) {
        existing.quantite++;
      } else {
        _cart.add(CartItem(medicine: medicine));
      }
    });
    _searchCtrl.clear();
  }

  void _removeFromCart(int index) {
    setState(() => _cart.removeAt(index));
  }

  void _updateQuantity(int index, int qty) {
    if (qty <= 0) {
      _removeFromCart(index);
      return;
    }
    setState(() => _cart[index].quantite = qty);
  }

  Future<void> _submitSale() async {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ajoutez au moins un médicament')),
      );
      return;
    }
    if (_modePaiement == 'especes' &&
        (double.tryParse(_montantRecuCtrl.text) ?? 0) < _total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Le montant reçu est insuffisant'),
            backgroundColor: AppTheme.error),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final data = {
      'items': _cart
          .map((c) =>
              {'medicineId': c.medicine.id, 'quantite': c.quantite})
          .toList(),
      'modePaiement': _modePaiement,
      if (_modePaiement == 'especes')
        'montantRecu': double.tryParse(_montantRecuCtrl.text) ?? _total,
    };

    final sale = await ref.read(salesProvider.notifier).createSale(data);
    setState(() => _isSubmitting = false);

    if (sale != null && mounted) {
      context.pushReplacement('/sales/${sale.id}/receipt');
    } else if (mounted) {
      final error = ref.read(salesProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error ?? 'Erreur lors de la vente'),
            backgroundColor: AppTheme.error),
      );
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _montantRecuCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final medicines = ref.watch(medicinesProvider).medicines;
    final query = _searchCtrl.text.toLowerCase();
    final filtered = query.isEmpty
        ? <MedicineModel>[]
        : medicines
            .where((m) =>
                m.nom.toLowerCase().contains(query) ||
                (m.dci?.toLowerCase().contains(query) ?? false))
            .take(8)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle vente'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Scanner',
            onPressed: () => setState(() => _showScanner = !_showScanner),
          ),
        ],
      ),
      body: Column(
        children: [
          // Scanner
          if (_showScanner)
            Container(
              height: 180,
              color: Colors.black,
              child: MobileScanner(
                onDetect: (capture) {
                  final code = capture.barcodes.first.rawValue;
                  if (code != null) {
                    setState(() {
                      _showScanner = false;
                      _searchCtrl.text = code;
                    });
                  }
                },
              ),
            ),

          // Search
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Rechercher un médicament...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              setState(() => _searchCtrl.clear());
                            })
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                if (filtered.isNotEmpty)
                  Container(
                    constraints: const BoxConstraints(maxHeight: 220),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final m = filtered[i];
                        return ListTile(
                          dense: true,
                          leading: const Icon(Icons.medication,
                              color: AppTheme.primary),
                          title: Text(m.nom,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          subtitle: Text(
                              '${AppUtils.formatCurrency(m.prixVente)} • Stock: ${m.stockTotal}'),
                          trailing: m.isOutOfStock
                              ? const Chip(
                                  label: Text('Rupture',
                                      style: TextStyle(
                                          color: AppTheme.error,
                                          fontSize: 11)),
                                )
                              : null,
                          onTap: m.isOutOfStock
                              ? null
                              : () => _addToCart(m),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),

          // Cart
          Expanded(
            child: _cart.isEmpty
                ? const EmptyState(
                    icon: Icons.shopping_cart_outlined,
                    title: 'Panier vide',
                    subtitle: 'Recherchez des médicaments pour les ajouter',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _cart.length,
                    itemBuilder: (_, i) {
                      final item = _cart[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(item.medicine.nom,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis),
                                    Text(
                                        AppUtils.formatCurrency(
                                            item.medicine.prixVente),
                                        style: const TextStyle(
                                            color: AppTheme.primary,
                                            fontSize: 12)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline),
                                    color: AppTheme.error,
                                    onPressed: () =>
                                        _updateQuantity(i, item.quantite - 1),
                                    iconSize: 20,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                        minWidth: 32, minHeight: 32),
                                  ),
                                  SizedBox(
                                    width: 28,
                                    child: Text('${item.quantite}',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15)),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    color: AppTheme.primary,
                                    onPressed: () =>
                                        _updateQuantity(i, item.quantite + 1),
                                    iconSize: 20,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                        minWidth: 32, minHeight: 32),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 4),
                              SizedBox(
                                width: 80,
                                child: Text(
                                  AppUtils.formatCurrency(item.total),
                                  textAlign: TextAlign.end,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Bottom checkout panel
          if (_cart.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Total
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('TOTAL',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      Text(
                        AppUtils.formatCurrency(_total),
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                            color: AppTheme.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Mode de paiement
                  DropdownButtonFormField<String>(
                    initialValue: _modePaiement,
                    decoration: const InputDecoration(
                      labelText: 'Mode de paiement',
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    items: AppConstants.paymentModes
                        .map((m) => DropdownMenuItem(
                            value: m['value'], child: Text(m['label']!)))
                        .toList(),
                    onChanged: (v) => setState(() => _modePaiement = v!),
                  ),

                  if (_modePaiement == 'especes') ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: _montantRecuCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Montant reçu (FCFA)',
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    if (_montantRecuCtrl.text.isNotEmpty && _monnaie > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Monnaie à rendre:',
                                style: TextStyle(color: AppTheme.textSecondary)),
                            Text(
                              AppUtils.formatCurrency(_monnaie),
                              style: const TextStyle(
                                  color: AppTheme.success,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: 14),
                  AppButton(
                    label: 'Valider la vente',
                    isLoading: _isSubmitting,
                    onPressed: _isSubmitting ? null : _submitSale,
                    icon: Icons.check_circle_outline,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
