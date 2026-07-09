import 'package:flutter/material.dart';
import '../models/dashboard_report_model.dart';
import '../services/report_service.dart';

class ReportProvider with ChangeNotifier {
  final ReportService _reportService;
  DashboardReportModel? _reportData;
  bool _isLoading = false;
  String? _errorMessage;

  ReportProvider(this._reportService);

  DashboardReportModel? get reportData => _reportData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDashboardReport() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _reportService.getDashboardReport();
      if (data != null) {
        _reportData = data;
      } else {
        _errorMessage = 'Gagal mengambil data laporan.';
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat laporan dashboard.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
