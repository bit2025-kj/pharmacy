import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException({required this.message, this.statusCode});

  factory ApiException.fromDioError(DioException error) {
    String message;
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = 'Délai de connexion dépassé. Vérifiez votre réseau.';
        break;
      case DioExceptionType.connectionError:
        message = 'Impossible de se connecter au serveur.';
        break;
      case DioExceptionType.badResponse:
        final data = error.response?.data;
        if (data is Map) {
          if (data['message'] != null) {
            message = data['message'];
          } else if (data['error'] != null) {
            message = data['error'];
          } else {
            message = 'Erreur serveur (${error.response?.statusCode})';
          }
        } else {
          message = 'Erreur serveur (${error.response?.statusCode})';
        }
        break;
      default:
        message = 'Une erreur est survenue.';
    }
    return ApiException(
        message: message, statusCode: error.response?.statusCode);
  }

  @override
  String toString() => message;
}
