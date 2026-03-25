import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/commande_model.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_exception.dart';

class CommandesRepository {
  final Dio _dio = DioClient.instance;

  Future<List<CommandeModel>> getCommandes({String? statut}) async {
    try {
      final response = await _dio.get('/commandes',
          queryParameters: statut != null ? {'statut': statut} : null);
      dynamic data = response.data;
      if (data is Map<String, dynamic>) {
        if (data.containsKey('data')) {
          data = data['data'];
        } else if (data.containsKey('commandes')) {
          data = data['commandes'];
        }
      }
      return (data as List).map((e) => CommandeModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<CommandeModel> createCommande(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/commandes', data: data);
      final raw = response.data;
      final map = (raw is Map && raw.containsKey('data')) ? raw['data'] : raw['commande'] ?? raw;
      return CommandeModel.fromJson(map as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<CommandeModel> updateCommande(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('/commandes/$id', data: data);
      final raw = response.data;
      final map = (raw is Map && raw.containsKey('data')) ? raw['data'] : raw['commande'] ?? raw;
      return CommandeModel.fromJson(map as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<CommandeModel> sendCommande(String id) async {
    try {
      final response = await _dio.patch('/commandes/$id/envoyer');
      final raw = response.data;
      final map = (raw is Map && raw.containsKey('data')) ? raw['data'] : raw['commande'] ?? raw;
      return CommandeModel.fromJson(map as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<CommandeModel> encaisserCommande(String id) async {
    try {
      final response = await _dio.post('/commandes/$id/encaisser');
      final raw = response.data;
      final map = (raw is Map && raw.containsKey('data')) ? raw['data'] : raw['commande'] ?? raw;
      return CommandeModel.fromJson(map as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

// ─── Provider ─────────────────────────────────────────────────────────────────
final commandesRepositoryProvider =
    Provider<CommandesRepository>((ref) => CommandesRepository());

class CommandesState {
  final List<CommandeModel> commandes;
  final bool isLoading;
  final String? error;

  const CommandesState(
      {this.commandes = const [], this.isLoading = false, this.error});

  CommandesState copyWith(
      {List<CommandeModel>? commandes, bool? isLoading, String? error}) {
    return CommandesState(
      commandes: commandes ?? this.commandes,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  List<CommandeModel> get envoyees =>
      commandes.where((c) => c.isSent).toList();
  List<CommandeModel> get brouillons =>
      commandes.where((c) => c.isDraft).toList();
}

class CommandesNotifier extends StateNotifier<CommandesState> {
  final CommandesRepository _repo;

  CommandesNotifier(this._repo) : super(const CommandesState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final list = await _repo.getCommandes();
      state = state.copyWith(commandes: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> create(Map<String, dynamic> data) async {
    try {
      final c = await _repo.createCommande(data);
      state = state.copyWith(commandes: [c, ...state.commandes]);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> update(String id, Map<String, dynamic> data) async {
    try {
      final updated = await _repo.updateCommande(id, data);
      final list = state.commandes.map((c) => c.id == id ? updated : c).toList();
      state = state.copyWith(commandes: list);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> send(String id) async {
    try {
      final updated = await _repo.sendCommande(id);
      final list = state.commandes.map((c) => c.id == id ? updated : c).toList();
      state = state.copyWith(commandes: list);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> encaisser(String id) async {
    try {
      final updated = await _repo.encaisserCommande(id);
      final list = state.commandes.map((c) => c.id == id ? updated : c).toList();
      state = state.copyWith(commandes: list);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }
}

final commandesProvider =
    StateNotifierProvider<CommandesNotifier, CommandesState>((ref) {
  return CommandesNotifier(ref.read(commandesRepositoryProvider));
});
