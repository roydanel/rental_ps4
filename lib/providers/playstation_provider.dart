import 'package:flutter/material.dart';
import '../models/playstation_model.dart';
import '../services/playstation_service.dart';

class PlaystationProvider with ChangeNotifier {
  final PlaystationService _playstationService;
  List<PlaystationModel> _playstations = [];
  bool _isLoading = false;
  String? _errorMessage;

  PlaystationProvider(this._playstationService);

  List<PlaystationModel> get playstations => _playstations;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchPlaystations({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _playstations = await _playstationService.getPlaystations(status: status);
    } catch (e) {
      _errorMessage = 'Gagal memuat data PlayStation.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addPlaystation(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _playstationService.createPlaystation(data);

    if (result['success'] == true) {
      await fetchPlaystations();
      return true;
    } else {
      _errorMessage = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> editPlaystation(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _playstationService.updatePlaystation(id, data);

    if (result['success'] == true) {
      await fetchPlaystations();
      return true;
    } else {
      _errorMessage = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> removePlaystation(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final success = await _playstationService.deletePlaystation(id);

    if (success) {
      _playstations.removeWhere((item) => item.id == id);
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = 'Gagal menghapus PlayStation.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
