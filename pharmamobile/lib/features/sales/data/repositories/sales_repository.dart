import 'package:dio/dio.dart';
import '../models/sale_model.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_exception.dart';

class SalesRepository {
  final Dio _dio = DioClient.instance;

  Future<List<SaleModel>> getSales({Map<String, dynamic>? filters}) async {
    try {
      final response =
          await _dio.get('/sales', queryParameters: filters);
      dynamic data = response.data;
      if (data is Map<String, dynamic>) {
        if (data.containsKey('data')) {
          data = data['data'];
        } else if (data.containsKey('sales')) {
          data = data['sales'];
        }
      }
      return (data as List).map((e) => SaleModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<SaleModel> createSale(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/sales', data: data);
      return SaleModel.fromJson(response.data['sale'] ?? response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> cancelSale(String id) async {
    try {
      await _dio.post('/sales/$id/annuler');
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<String> getReceiptUrl(String id) async {
    return '${_dio.options.baseUrl}/sales/$id/recu';
  }
}
