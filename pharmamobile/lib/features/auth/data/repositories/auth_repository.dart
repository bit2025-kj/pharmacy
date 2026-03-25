import 'package:dio/dio.dart';
import '../../data/models/user_model.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/storage/storage_service.dart';

class AuthRepository {
  final Dio _dio = DioClient.instance;

  Future<UserModel> login(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      final responseData = response.data;

      // Les données sont dans "data"
      final data = responseData['data'];

      if (data == null) {
        throw Exception("Structure API invalide : champ 'data' absent");
      }

      final accessToken = data['accessToken'];
      final refreshToken = data['refreshToken'];

      if (accessToken == null || refreshToken == null) {
        throw Exception("Tokens manquants dans la réponse");
      }

      await StorageService.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );

      final user = UserModel.fromJson(data['user']);

      await StorageService.saveUserRole(user.role);
      await StorageService.saveUserId(user.id);

      return user;

    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<UserModel> getProfile() async {
    try {
      final response = await _dio.get('/auth/me');
      final data = response.data['data'] ?? response.data;
      return UserModel.fromJson(data['user'] ?? data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    try {
      await _dio.patch('/auth/change-password', data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } catch (_) {}
    await StorageService.clearAll();
  }
}
