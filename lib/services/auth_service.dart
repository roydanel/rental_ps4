import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/user_model.dart';

class AuthService {
  final ApiClient _apiClient;

  AuthService(this._apiClient);

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiClient.dio.post('/login', data: {
        'email': email,
        'password': password,
      });

      if (response.data['success'] == true) {
        final data = response.data['data'];
        return {
          'success': true,
          'user': UserModel.fromJson(data['user']),
          'token': data['token'] as String,
          'message': response.data['message'] as String,
        };
      }
      return {
        'success': false,
        'message': response.data['message'] ?? 'Gagal login',
      };
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Koneksi gagal';
      return {'success': false, 'message': message};
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String phone,
    required String address,
  }) async {
    try {
      final response = await _apiClient.dio.post('/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'phone': phone,
        'address': address,
      });

      if (response.data['success'] == true) {
        final data = response.data['data'];
        return {
          'success': true,
          'user': UserModel.fromJson(data['user']),
          'token': data['token'] as String,
          'message': response.data['message'] as String,
        };
      }
      return {
        'success': false,
        'message': response.data['message'] ?? 'Gagal registrasi',
      };
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Koneksi gagal';
      return {'success': false, 'message': message};
    }
  }

  Future<bool> logout() async {
    try {
      final response = await _apiClient.dio.post('/logout');
      return response.data['success'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _apiClient.dio.post('/reset-password', data: {
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });

      return {
        'success': response.data['success'] == true,
        'message': response.data['message'] ?? 'Selesai memproses reset password',
      };
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Gagal memproses reset password';
      return {'success': false, 'message': message};
    }
  }

  Future<UserModel?> getMe() async {
    try {
      final response = await _apiClient.dio.get('/me');
      if (response.data['success'] == true) {
        return UserModel.fromJson(response.data['data']);
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
