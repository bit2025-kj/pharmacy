import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/stock_summary_model.dart';
import '../models/lot_model.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_exception.dart';

class StockRepository {
  final Dio _dio = DioClient.instance;

  Future<List<StockSummaryModel>> getStockSummary() async {
    try {
      final response = await _dio.get('/stock/summary');
      // Backend returns: { success: true, data: { medicines: [...], stats: {}, lotsExpirants: [] } }
      dynamic raw = response.data;
      List<dynamic> list;
      if (raw is Map) {
        // Navigate into data.medicines (the actual backend shape)
        final inner = raw['data'];
        if (inner is Map && inner.containsKey('medicines')) {
          list = inner['medicines'] as List;
        } else if (inner is List) {
          list = inner;
        } else {
          list = [];
        }
      } else if (raw is List) {
        list = raw;
      } else {
        list = [];
      }
      return list.map((e) => StockSummaryModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<LotModel> addLot(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/stock/entry', data: data);
      final respData = response.data['lot'] ?? response.data['data'] ?? response.data;
      return LotModel.fromJson(respData);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

final stockRepositoryProvider = Provider<StockRepository>((ref) => StockRepository());
