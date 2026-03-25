import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/lot_model.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_exception.dart';

class LotRepository {
  final Dio _dio = DioClient.instance;

  Future<List<LotModel>> getLotsByMedicine(String medicineId) async {
    try {
      final response = await _dio.get('/lots', queryParameters: {'medicineId': medicineId});
      dynamic data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        data = data['data'];
      }
      return (data as List).map((e) => LotModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<LotModel> updateLotStatus(String lotId, bool actif) async {
    try {
      final response = await _dio.patch('/lots/$lotId', data: {'actif': actif});
      dynamic data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        data = data['data'];
      }
      return LotModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final lotRepositoryProvider = Provider<LotRepository>((ref) => LotRepository());
