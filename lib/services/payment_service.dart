import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/payment_model.dart';

class PaymentService {
  final ApiClient _apiClient;

  PaymentService(this._apiClient);

  Future<List<PaymentModel>> getPayments() async {
    try {
      final response = await _apiClient.dio.get('/payments');
      if (response.data['success'] == true) {
        final list = response.data['data'] as List;
        return list.map((i) => PaymentModel.fromJson(i)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>> createPayment({
    required int rentalId,
    required String paymentMethod,
    required String paymentStatus,
    required double amountPaid,
  }) async {
    try {
      final response = await _apiClient.dio.post('/payments', data: {
        'rental_id': rentalId,
        'payment_method': paymentMethod,
        'payment_status': paymentStatus,
        'amount_paid': amountPaid,
      });

      return {
        'success': response.data['success'] == true,
        'payment': response.data['success'] == true ? PaymentModel.fromJson(response.data['data']) : null,
        'message': response.data['message'] ?? 'Berhasil mencatat pembayaran',
      };
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Gagal memproses pembayaran';
      return {'success': false, 'message': message};
    }
  }
}
