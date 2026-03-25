import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/alert_model.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_exception.dart';

class AlertsRepository {
  final Dio _dio = DioClient.instance;

  Future<List<AlertModel>> getAlerts() async {
    try {
      final response = await _dio.get('/alerts');
      dynamic data = response.data;
      if (data is Map<String, dynamic>) {
        if (data.containsKey('data')) {
          data = data['data'];
        } else if (data.containsKey('alerts')) {
          data = data['alerts'];
        }
      }
      return (data as List).map((e) => AlertModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _dio.patch('/alerts/$id/lu');
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final alertsRepositoryProvider =
    Provider<AlertsRepository>((ref) => AlertsRepository());

class AlertsState {
  final List<AlertModel> alerts;
  final bool isLoading;
  final String? error;

  const AlertsState(
      {this.alerts = const [], this.isLoading = false, this.error});

  AlertsState copyWith(
      {List<AlertModel>? alerts, bool? isLoading, String? error}) {
    return AlertsState(
      alerts: alerts ?? this.alerts,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  int get unreadCount => alerts.where((a) => !a.lu).length;
}

class AlertsNotifier extends StateNotifier<AlertsState> {
  final AlertsRepository _repo;

  AlertsNotifier(this._repo) : super(const AlertsState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final alerts = await _repo.getAlerts();
      state = state.copyWith(alerts: alerts, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _repo.markAsRead(id);
      final updated = state.alerts
          .map((a) => a.id == id
              ? AlertModel(
                  id: a.id,
                  type: a.type,
                  medicineId: a.medicineId,
                  medicineNom: a.medicineNom,
                  valeur: a.valeur,
                  lu: true,
                  createdAt: a.createdAt)
              : a)
          .toList();
      state = state.copyWith(alerts: updated);
    } catch (_) {}
  }
}

final alertsProvider =
    StateNotifierProvider<AlertsNotifier, AlertsState>((ref) {
  return AlertsNotifier(ref.read(alertsRepositoryProvider));
});
