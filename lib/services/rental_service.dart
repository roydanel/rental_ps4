import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/rental_model.dart';
import '../models/rental_package_model.dart';

class RentalService {
  final ApiClient _apiClient;

  RentalService(this._apiClient);

  Future<List<RentalModel>> getRentals({String? status}) async {
    try {
      final response = await _apiClient.dio.get(
        '/rentals',
        queryParameters: status != null ? {'status': status} : null,
      );

      if (response.data['success'] == true) {
        final list = response.data['data'] as List;
        return list.map((i) => RentalModel.fromJson(i)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<RentalModel?> getRental(int id) async {
    try {
      final response = await _apiClient.dio.get('/rentals/$id');
      if (response.data['success'] == true) {
        return RentalModel.fromJson(response.data['data']);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> createBooking(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post('/rentals', data: data);
      return {
        'success': response.data['success'] == true,
        'rental': response.data['success'] == true ? RentalModel.fromJson(response.data['data']) : null,
        'message': response.data['message'] ?? 'Berhasil melakukan booking',
      };
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Gagal memproses booking';
      return {'success': false, 'message': message};
    }
  }

  Future<Map<String, dynamic>> processRental(int id) async {
    try {
      final response = await _apiClient.dio.post('/rentals/$id/process');
      return {
        'success': response.data['success'] == true,
        'message': response.data['message'] ?? 'Rental berhasil diproses',
      };
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Gagal memproses rental';
      return {'success': false, 'message': message};
    }
  }

  Future<Map<String, dynamic>> returnPlaystation(int id, double customFine) async {
    try {
      final response = await _apiClient.dio.post('/rentals/$id/return', data: {
        'custom_fine': customFine,
      });
      return {
        'success': response.data['success'] == true,
        'message': response.data['message'] ?? 'PlayStation berhasil dikembalikan',
      };
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Gagal mengembalikan PlayStation';
      return {'success': false, 'message': message};
    }
  }

  Future<Map<String, dynamic>> cancelRental(int id) async {
    try {
      final response = await _apiClient.dio.post('/rentals/$id/cancel');
      return {
        'success': response.data['success'] == true,
        'message': response.data['message'] ?? 'Rental berhasil dibatalkan',
      };
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Gagal membatalkan rental';
      return {'success': false, 'message': message};
    }
  }

  Future<List<RentalPackageModel>> getPackages() async {
    try {
      final response = await _apiClient.dio.get('/packages');
      if (response.data['success'] == true) {
        final list = response.data['data'] as List;
        return list.map((i) => RentalPackageModel.fromJson(i)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
