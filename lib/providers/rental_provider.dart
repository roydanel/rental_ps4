import 'package:flutter/material.dart';
import '../models/rental_model.dart';
import '../models/rental_package_model.dart';
import '../services/rental_service.dart';

class RentalProvider with ChangeNotifier {
  final RentalService _rentalService;
  List<RentalModel> _rentals = [];
  List<RentalPackageModel> _packages = [];
  bool _isLoading = false;
  String? _errorMessage;

  RentalProvider(this._rentalService);

  List<RentalModel> get rentals => _rentals;
  List<RentalPackageModel> get packages => _packages;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchRentals({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _rentals = await _rentalService.getRentals(status: status);
    } catch (e) {
      _errorMessage = 'Gagal memuat data sewa/booking.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPackages() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _packages = await _rentalService.getPackages();
    } catch (e) {
      _errorMessage = 'Gagal memuat data paket rental.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> bookRental(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _rentalService.createBooking(data);

    if (result['success'] == true) {
      await fetchRentals();
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> process(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _rentalService.processRental(id);

    if (result['success'] == true) {
      await fetchRentals();
      return true;
    } else {
      _errorMessage = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> returnPS(int id, double customFine) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _rentalService.returnPlaystation(id, customFine);

    if (result['success'] == true) {
      await fetchRentals();
      return true;
    } else {
      _errorMessage = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancel(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _rentalService.cancelRental(id);

    if (result['success'] == true) {
      await fetchRentals();
      return true;
    } else {
      _errorMessage = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
