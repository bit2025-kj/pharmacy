import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/stock_summary_model.dart';
import '../repositories/stock_repository.dart';

class StockState {
  final List<StockSummaryModel> stockItems;
  final bool isLoading;
  final String? error;

  const StockState({
    this.stockItems = const [],
    this.isLoading = false,
    this.error,
  });

  StockState copyWith({
    List<StockSummaryModel>? stockItems,
    bool? isLoading,
    String? error,
  }) {
    return StockState(
      stockItems: stockItems ?? this.stockItems,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class StockNotifier extends StateNotifier<StockState> {
  final StockRepository _repo;

  StockNotifier(this._repo) : super(const StockState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final items = await _repo.getStockSummary();
      state = state.copyWith(stockItems: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> addLot(Map<String, dynamic> data) async {
    try {
      await _repo.addLot(data);
      // Reload stock to get updated quantities
      await load();
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }
}

final stockProvider = StateNotifierProvider<StockNotifier, StockState>((ref) {
  return StockNotifier(ref.read(stockRepositoryProvider));
});
