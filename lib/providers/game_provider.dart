import 'package:flutter/material.dart';
import '../models/game_model.dart';
import '../services/game_service.dart';

class GameProvider with ChangeNotifier {
  final GameService _gameService;
  List<GameModel> _games = [];
  bool _isLoading = false;
  String? _errorMessage;

  GameProvider(this._gameService);

  List<GameModel> get games => _games;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchGames({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _games = await _gameService.getGames(status: status);
    } catch (e) {
      _errorMessage = 'Gagal memuat data game.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addGame(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _gameService.createGame(data);

    if (result['success'] == true) {
      await fetchGames();
      return true;
    } else {
      _errorMessage = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> editGame(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _gameService.updateGame(id, data);

    if (result['success'] == true) {
      await fetchGames();
      return true;
    } else {
      _errorMessage = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeGame(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final success = await _gameService.deleteGame(id);

    if (success) {
      _games.removeWhere((item) => item.id == id);
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = 'Gagal menghapus game.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
