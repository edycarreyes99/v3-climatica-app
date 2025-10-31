import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/repositories/country_repository.dart';

class CountryProvider extends ChangeNotifier {
  final CountryRepository repository;

  CountryProvider({required this.repository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Sync countries from API to local database
  Future<void> syncCountries() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.syncCountry();
    } catch (e) {
      _errorMessage = '$e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    notifyListeners();
  }
}
