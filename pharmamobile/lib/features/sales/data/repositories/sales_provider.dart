import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/sale_model.dart';
import '../repositories/sales_repository.dart';

final salesRepositoryProvider =
    Provider<SalesRepository>((ref) => SalesRepository());

class SalesState {
  final List<SaleModel> sales;
  final bool isLoading;
  final String? error;
  final SaleModel? lastCreated;

  const SalesState({
    this.sales = const [],
    this.isLoading = false,
    this.error,
    this.lastCreated,
  });

  SalesState copyWith({
    List<SaleModel>? sales,
    bool? isLoading,
    String? error,
    SaleModel? lastCreated,
  }) {
    return SalesState(
      sales: sales ?? this.sales,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      lastCreated: lastCreated ?? this.lastCreated,
    );
  }
}

class SalesNotifier extends StateNotifier<SalesState> {
  final SalesRepository _repo;

  SalesNotifier(this._repo) : super(const SalesState()) {
    load();
  }

  Future<void> load({Map<String, dynamic>? filters}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final sales = await _repo.getSales(filters: filters);
      state = state.copyWith(sales: sales, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<SaleModel?> createSale(Map<String, dynamic> data) async {
    try {
      final sale = await _repo.createSale(data);
      state = state.copyWith(
          sales: [sale, ...state.sales], lastCreated: sale);
      return sale;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<bool> cancelSale(String id) async {
    try {
      await _repo.cancelSale(id);
      final updated = state.sales
          .map((s) => s.id == id
              ? SaleModel(
                  id: s.id,
                  reference: s.reference,
                  items: s.items,
                  total: s.total,
                  modePaiement: s.modePaiement,
                  statut: 'annule',
                  createdAt: s.createdAt)
              : s)
          .toList();
      state = state.copyWith(sales: updated);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }
}

final salesProvider =
    StateNotifierProvider<SalesNotifier, SalesState>((ref) {
  return SalesNotifier(ref.read(salesRepositoryProvider));
});
