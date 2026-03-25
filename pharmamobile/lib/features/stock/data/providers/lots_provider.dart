import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/lot_model.dart';
import '../repositories/lot_repository.dart';

class LotsState {
  final List<LotModel> lots;
  final bool isLoading;
  final String? error;

  const LotsState({
    this.lots = const [],
    this.isLoading = false,
    this.error,
  });

  LotsState copyWith({
    List<LotModel>? lots,
    bool? isLoading,
    String? error,
  }) {
    return LotsState(
      lots: lots ?? this.lots,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class LotsNotifier extends StateNotifier<LotsState> {
  final LotRepository _repo;

  LotsNotifier(this._repo) : super(const LotsState());

  Future<void> loadLotsForMedicine(String medicineId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final items = await _repo.getLotsByMedicine(medicineId);
      state = state.copyWith(lots: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> toggleLotStatus(String lotId, bool currentStatus) async {
    try {
      final updated = await _repo.updateLotStatus(lotId, !currentStatus);
      final newLots = state.lots.map((l) => l.id == lotId ? updated : l).toList();
      state = state.copyWith(lots: newLots);
      return true;
    } catch (e) {
      state = state.copyWith(error: 'Erreur mise à jour lot: $e');
      return false;
    }
  }
}

final lotsProvider = StateNotifierProvider<LotsNotifier, LotsState>((ref) {
  return LotsNotifier(ref.read(lotRepositoryProvider));
});
