import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/report_models.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_exception.dart';

class ReportRepository {
  final Dio _dio = DioClient.instance;

  Future<MonthlyReportModel> getMonthlyReport() async {
    try {
      final response = await _dio.get('/reports/monthly', queryParameters: {'format': 'json'});
      final data = response.data['data'] ?? response.data;
      return MonthlyReportModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<StockReportModel> getStockReport() async {
    try {
      final response = await _dio.get('/reports/stock', queryParameters: {'format': 'json'});
      final data = response.data['data'] ?? response.data;
      return StockReportModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
  
  Future<String> downloadMonthlyReport() async {
      return '${_dio.options.baseUrl}/reports/monthly?format=pdf';
  }
  
  Future<String> downloadStockReport() async {
      return '${_dio.options.baseUrl}/reports/stock?format=xlsx';
  }
}

final reportRepositoryProvider = Provider<ReportRepository>((ref) => ReportRepository());
