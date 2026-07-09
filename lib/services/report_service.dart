import '../core/api_client.dart';
import '../models/dashboard_report_model.dart';

class ReportService {
  final ApiClient _apiClient;

  ReportService(this._apiClient);

  Future<DashboardReportModel?> getDashboardReport() async {
    try {
      final response = await _apiClient.dio.get('/reports/dashboard');
      if (response.data['success'] == true) {
        return DashboardReportModel.fromJson(response.data['data']);
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
