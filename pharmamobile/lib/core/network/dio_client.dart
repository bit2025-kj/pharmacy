import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

class DioClient {
  static late Dio _dio;
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  // M7: Use Completer to prevent concurrent token refresh race conditions
  static Completer<String?>? _refreshCompleter;

  static Future<void> init() async {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    _dio.interceptors.add(_authInterceptor());
  }

  static Dio get instance => _dio;

  /// Refreshes the access token. If a refresh is already in progress,
  /// returns the same Future so all concurrent 401s wait for one refresh.
  static Future<String?> _refreshAccessToken() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<String?>();
    try {
      final refreshToken =
          await _storage.read(key: AppConstants.refreshTokenKey);
      if (refreshToken == null) throw Exception('No refresh token');

      final response = await _dio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final newAccessToken = response.data['accessToken'] as String?;
      if (newAccessToken == null) {
        throw Exception('No access token in refresh response');
      }

      await _storage.write(
          key: AppConstants.accessTokenKey, value: newAccessToken);
      _refreshCompleter!.complete(newAccessToken);
      return newAccessToken;
    } catch (e) {
      _refreshCompleter!.completeError(e);
      // M8: Clear storage but rethrow so callers know the refresh failed
      await _storage.deleteAll();
      rethrow;
    } finally {
      _refreshCompleter = null;
    }
  }

  static InterceptorsWrapper _authInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token =
            await _storage.read(key: AppConstants.accessTokenKey);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException error, handler) async {
        if (error.response?.statusCode == 401 &&
            !error.requestOptions.path.contains('/auth/refresh')) {
          try {
            final newToken = await _refreshAccessToken();
            if (newToken != null) {
              error.requestOptions.headers['Authorization'] =
                  'Bearer $newToken';
              final retryResponse = await _dio.fetch(error.requestOptions);
              return handler.resolve(retryResponse);
            }
          } catch (_) {
            // Refresh failed — propagate 401 to caller so UI can redirect to login
          }
        }
        return handler.next(error);
      },
    );
  }
}
