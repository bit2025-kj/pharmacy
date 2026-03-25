import 'package:dio/dio.dart';
import '../models/medicine_model.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_exception.dart';

class MedicinesRepository {
  final Dio _dio = DioClient.instance;

  Future<List<MedicineModel>> getMedicines({String? search}) async {
    try {
      final params = <String, dynamic>{'withStock': 'true'};
      if (search != null && search.isNotEmpty) params['search'] = search;
      final response = await _dio.get('/medicines', queryParameters: params);
      dynamic data = response.data;
      if (data is Map<String, dynamic>) {
        data = data['data'] ?? data['medicines'] ?? data;
      }
      return (data as List).map((e) => MedicineModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<MedicineModel> getMedicine(String id) async {
    try {
      final response = await _dio.get('/medicines/$id');
      // Backend returns: { success: true, data: { ...medicine, lots: [...], quantiteTotale: N } }
      final raw = response.data;
      final map = (raw is Map && raw.containsKey('data')) ? raw['data'] : raw;
      return MedicineModel.fromJson(map as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<MedicineModel> createMedicine(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/medicines', data: data);
      final raw = response.data;
      final map = (raw is Map && raw.containsKey('data')) ? raw['data'] : raw;
      return MedicineModel.fromJson(map as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<MedicineModel> updateMedicine(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('/medicines/$id', data: data);
      final raw = response.data;
      final map = (raw is Map && raw.containsKey('data')) ? raw['data'] : raw;
      return MedicineModel.fromJson(map as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> deleteMedicine(String id) async {
    try {
      await _dio.delete('/medicines/$id');
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
