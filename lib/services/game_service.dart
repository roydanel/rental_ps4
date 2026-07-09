import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/game_model.dart';

class GameService {
  final ApiClient _apiClient;

  GameService(this._apiClient);

  Future<List<GameModel>> getGames({String? status}) async {
    try {
      final response = await _apiClient.dio.get(
        '/games',
        queryParameters: status != null ? {'status': status} : null,
      );

      if (response.data['success'] == true) {
        final list = response.data['data'] as List;
        return list.map((i) => GameModel.fromJson(i)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<GameModel?> getGame(int id) async {
    try {
      final response = await _apiClient.dio.get('/games/$id');
      if (response.data['success'] == true) {
        return GameModel.fromJson(response.data['data']);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> createGame(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post('/games', data: data);
      return {
        'success': response.data['success'] == true,
        'message': response.data['message'] ?? 'Berhasil membuat data game',
      };
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Gagal membuat data game';
      return {'success': false, 'message': message};
    }
  }

  Future<Map<String, dynamic>> updateGame(int id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.put('/games/$id', data: data);
      return {
        'success': response.data['success'] == true,
        'message': response.data['message'] ?? 'Berhasil mengubah data game',
      };
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Gagal mengubah data game';
      return {'success': false, 'message': message};
    }
  }

  Future<bool> deleteGame(int id) async {
    try {
      final response = await _apiClient.dio.delete('/games/$id');
      return response.data['success'] == true;
    } catch (_) {
      return false;
    }
  }
}
