import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_exception.dart';

class UsersRepository {
  final Dio _dio = DioClient.instance;

  Future<List<UserModel>> getUsers() async {
    try {
      final response = await _dio.get('/users');
      dynamic data = response.data;
      if (data is Map<String, dynamic>) {
        if (data.containsKey('data')) {
          data = data['data'];
        } else if (data.containsKey('users')) {
          data = data['users'];
        }
      }
      return (data as List).map((e) => UserModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<UserModel> createUser(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/users', data: data);
      final raw = response.data;
      final map = (raw is Map && raw.containsKey('data')) ? raw['data'] : raw['user'] ?? raw;
      return UserModel.fromJson(map as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> resetPassword(String id, String newPassword) async {
    try {
      await _dio.patch('/users/$id/reset-password',
          data: {'newPassword': newPassword});
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<UserModel> toggleActif(String id) async {
    try {
      final response = await _dio.patch('/users/$id/toggle-actif');
      final raw = response.data;
      final map = (raw is Map && raw.containsKey('data')) ? raw['data'] : raw['user'] ?? raw;
      return UserModel.fromJson(map as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final usersRepositoryProvider =
    Provider<UsersRepository>((ref) => UsersRepository());

class UsersState {
  final List<UserModel> users;
  final bool isLoading;
  final String? error;

  const UsersState(
      {this.users = const [], this.isLoading = false, this.error});

  UsersState copyWith(
      {List<UserModel>? users, bool? isLoading, String? error}) {
    return UsersState(
      users: users ?? this.users,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class UsersNotifier extends StateNotifier<UsersState> {
  final UsersRepository _repo;

  UsersNotifier(this._repo) : super(const UsersState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final users = await _repo.getUsers();
      state = state.copyWith(users: users, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> create(Map<String, dynamic> data) async {
    try {
      final user = await _repo.createUser(data);
      state = state.copyWith(users: [...state.users, user]);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> resetPassword(String id, String newPassword) async {
    try {
      await _repo.resetPassword(id, newPassword);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<void> toggleActif(String id) async {
    try {
      final updated = await _repo.toggleActif(id);
      final list =
          state.users.map((u) => u.id == id ? updated : u).toList();
      state = state.copyWith(users: list);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final usersProvider =
    StateNotifierProvider<UsersNotifier, UsersState>((ref) {
  return UsersNotifier(ref.read(usersRepositoryProvider));
});
