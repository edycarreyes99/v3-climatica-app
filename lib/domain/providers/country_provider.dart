import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/api/controllers/country_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/country/country_sync_response.dart';
import 'package:v3_climatica_app/data/db/entities/country_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/country_repository.dart';
import 'package:v3_climatica_app/domain/models/country_model.dart';

class CountryProvider extends ChangeNotifier {
  final CountryRepository repository;
  final CountryController controller;

  CountryProvider({required this.repository,required this.controller});

  List<CountryModel> _countries = [];
  List<CountryModel> get countries => _countries;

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
      final CountrySyncResponse response = await controller.syncCountry();

      // Map DTOs to CountryEntity objects
      final List<CountryEntity> countries = response.data.map((dto) {
        return CountryEntity(
          countryId: dto.countryId,
          name: dto.name,
          entryNumber: dto.entryNumber,
          isoAlpha2Code: dto.isoAlpha2Code,
          phoneDigits: dto.phoneDigits,
          status: dto.status,
        );
      }).toList();

      //replace local database data with the fetched data
      await repository.syncCountry(countries);

    } catch (e) {
      _errorMessage = '$e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCountries() async {
    _isLoading = true;
    notifyListeners();

    try {
      final entities =await repository.getAll();

      _countries = entities
          .map(
            (e) => CountryModel(
              name: e.name,
              isoAlpha2Code: e.isoAlpha2Code,
              phoneCode: e.entryNumber.toString(),
              phoneDigits: e.phoneDigits,
            ),
          )
          .toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _countries = []; //clear stored data
    notifyListeners();
  }
}
