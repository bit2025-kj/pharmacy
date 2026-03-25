import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/activity_model.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_exception.dart';

class ActivityRepository {
  final Dio _dio = DioClient.instance;

  Future<List<ActivityModel>> getActivities({
    String? userId,
    String? action,
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'page': page,
        'limit': limit,
      };
      if (userId != null && userId.isNotEmpty) queryParams['userId'] = userId;
      if (action != null && action.isNotEmpty) queryParams['action'] = action;

      final response = await _dio.get('/activity', queryParameters: queryParams);
      
      dynamic data = response.data;
      if (data is Map<String, dynamic>) {
        if (data.containsKey('data')) {
          data = data['data'];
        }
      }
      
      return (data as List).map((e) => ActivityModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final activityRepositoryProvider = Provider<ActivityRepository>((ref) => ActivityRepository());
