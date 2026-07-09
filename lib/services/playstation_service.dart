import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/playstation_model.dart';

class PlaystationService {
  final ApiClient _apiClient;

  PlaystationService(this._apiClient);

  Future<List<PlaystationModel>> getPlaystations({String? status}) async {
    try {
      final response = await _apiClient.dio.get(
        '/playstations',
        queryParameters: status != null ? {'status': status} : null,
      );

      if (response.data['success'] == true) {
        final list = response.data['data'] as List;
        return list.map((i) => PlaystationModel.fromJson(i)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<PlaystationModel?> getPlaystation(int id) async {
    try {
      final response = await _apiClient.dio.get('/playstations/$id');
      if (response.data['success'] == true) {
        return PlaystationModel.fromJson(response.data['data']);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> createPlaystation(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post('/playstations', data: data);
      return {
        'success': response.data['success'] == true,
        'message': response.data['message'] ?? 'Berhasil membuat data',
      };
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Gagal membuat data';
      return {'success': false, 'message': message};
    }
  }

  Future<Map<String, dynamic>> updatePlaystation(int id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.put('/playstations/$id', data: data);
      return {
        'success': response.data['success'] == true,
        'message': response.data['message'] ?? 'Berhasil mengubah data',
      };
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Gagal mengubah data';
      return {'success': false, 'message': message};
    }
  }

  Future<bool> deletePlaystation(int id) async {
    try {
      final response = await _apiClient.dio.delete('/playstations/$id');
      return response.data['success'] == true;
    } catch (_) {
      return false;
    }
  }
}
