import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

class DioClient {
  static late Dio _dio;
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static bool _isRefreshing = false;
  static final List<Function> _retryQueue = [];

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

  static InterceptorsWrapper _authInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: AppConstants.accessTokenKey);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException error, handler) async {
        if (error.response?.statusCode == 401 &&
            !error.requestOptions.path.contains('/auth/refresh')) {
          if (_isRefreshing) {
            _retryQueue.add(() async {
              final token =
                  await _storage.read(key: AppConstants.accessTokenKey);
              error.requestOptions.headers['Authorization'] = 'Bearer $token';
              final retry = await _dio.fetch(error.requestOptions);
              handler.resolve(retry);
            });
            return;
          }

          _isRefreshing = true;
          try {
            final refreshToken =
                await _storage.read(key: AppConstants.refreshTokenKey);
            if (refreshToken == null) throw Exception('No refresh token');

            final response = await _dio.post('/auth/refresh',
                data: {'refreshToken': refreshToken});
            final newAccessToken = response.data['accessToken'];

            await _storage.write(
                key: AppConstants.accessTokenKey, value: newAccessToken);

            // Retry queued requests
            for (final retry in _retryQueue) {
              retry();
            }
            _retryQueue.clear();

            // Retry original request
            error.requestOptions.headers['Authorization'] =
                'Bearer $newAccessToken';
            final retryResponse = await _dio.fetch(error.requestOptions);
            return handler.resolve(retryResponse);
          } catch (e) {
            await _storage.deleteAll();
            _retryQueue.clear();
          } finally {
            _isRefreshing = false;
          }
        }
        return handler.next(error);
      },
    );
  }
}
