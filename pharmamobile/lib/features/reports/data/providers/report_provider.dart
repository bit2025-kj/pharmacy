import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/report_models.dart';
import '../repositories/report_repository.dart';

class ReportState {
  final MonthlyReportModel? monthlyReport;
  final StockReportModel? stockReport;
  final bool isLoading;
  final String? error;

  const ReportState({
    this.monthlyReport,
    this.stockReport,
    this.isLoading = false,
    this.error,
  });

  ReportState copyWith({
    MonthlyReportModel? monthlyReport,
    StockReportModel? stockReport,
    bool? isLoading,
    String? error,
  }) {
    return ReportState(
      monthlyReport: monthlyReport ?? this.monthlyReport,
      stockReport: stockReport ?? this.stockReport,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ReportNotifier extends StateNotifier<ReportState> {
  final ReportRepository _repo;

  ReportNotifier(this._repo) : super(const ReportState());

  Future<void> loadMonthlyReport() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final report = await _repo.getMonthlyReport();
      state = state.copyWith(monthlyReport: report, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadStockReport() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final report = await _repo.getStockReport();
      state = state.copyWith(stockReport: report, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadAll() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _repo.getMonthlyReport(),
        _repo.getStockReport(),
      ]);
      state = state.copyWith(
        monthlyReport: results[0] as MonthlyReportModel,
        stockReport: results[1] as StockReportModel,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<String> getMonthlyReportUrl() async {
      return await _repo.downloadMonthlyReport();
  }

  Future<String> getStockReportUrl() async {
      return await _repo.downloadStockReport();
  }
}

final reportProvider = StateNotifierProvider<ReportNotifier, ReportState>((ref) {
  return ReportNotifier(ref.read(reportRepositoryProvider));
});
