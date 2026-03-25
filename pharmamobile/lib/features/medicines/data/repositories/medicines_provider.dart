import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/medicine_model.dart';
import '../repositories/medicines_repository.dart';

// Repository provider
final medicinesRepositoryProvider =
    Provider<MedicinesRepository>((ref) => MedicinesRepository());

// Medicines list state
class MedicinesState {
  final List<MedicineModel> medicines;
  final bool isLoading;
  final String? error;
  final String searchQuery;

  const MedicinesState({
    this.medicines = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
  });

  MedicinesState copyWith({
    List<MedicineModel>? medicines,
    bool? isLoading,
    String? error,
    String? searchQuery,
  }) {
    return MedicinesState(
      medicines: medicines ?? this.medicines,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  List<MedicineModel> get filtered {
    if (searchQuery.isEmpty) return medicines;
    final q = searchQuery.toLowerCase();
    return medicines
        .where((m) =>
            m.nom.toLowerCase().contains(q) ||
            (m.dci?.toLowerCase().contains(q) ?? false))
        .toList();
  }
}

class MedicinesNotifier extends StateNotifier<MedicinesState> {
  final MedicinesRepository _repo;

  MedicinesNotifier(this._repo) : super(const MedicinesState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final medicines = await _repo.getMedicines();
      state = state.copyWith(medicines: medicines, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void search(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<bool> create(Map<String, dynamic> data) async {
    try {
      final medicine = await _repo.createMedicine(data);
      state = state.copyWith(medicines: [...state.medicines, medicine]);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> update(String id, Map<String, dynamic> data) async {
    try {
      final updated = await _repo.updateMedicine(id, data);
      final list = state.medicines
          .map((m) => m.id == id ? updated : m)
          .toList();
      state = state.copyWith(medicines: list);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> delete(String id) async {
    try {
      await _repo.deleteMedicine(id);
      final list = state.medicines.where((m) => m.id != id).toList();
      state = state.copyWith(medicines: list);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }
}

final medicinesProvider =
    StateNotifierProvider<MedicinesNotifier, MedicinesState>((ref) {
  return MedicinesNotifier(ref.read(medicinesRepositoryProvider));
});
