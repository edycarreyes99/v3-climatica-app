import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/api/controllers/country_department_controller.dart';
import 'package:v3_climatica_app/data/db/entities/country_department_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/country_department_repository.dart';
import 'package:v3_climatica_app/domain/models/country_department_model.dart';

class CountryDepartmentProvider extends ChangeNotifier {
  final CountryDepartmentRepository repository;
  final CountryDepartmentController controller;

  CountryDepartmentProvider({
    required this.repository,
    required this.controller,
  });

  List<CountryDepartmentModel> countryDepartmentList = [];
  bool isLoading = false;

  Future<void> syncCountryDepartment() async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await controller.syncCountryDepartment();

      if (response.data == null) {
        isLoading = false;
        notifyListeners();
        return;
      }

      final countryDepartmentItems = response.data!;

      final entities = countryDepartmentItems.map((dto) {
        return CountryDepartmentEntity(
          countryDepartmentId: dto.countryDepartmentId,
          countryId: dto.countryId,
          countryEntryNumber: dto.countryEntryNumber,
          name: dto.name,
          code: dto.code,
          latitude: dto.latitude,
          longitude: dto.longitude,
        );
      }).toList();

      await repository.syncCountryDepartment(entities);

      countryDepartmentList = entities
          .map(
            (e) => CountryDepartmentModel(
              countryDepartmentId: e.countryDepartmentId ?? 0,
              countryId: e.countryId,
              countryEntryNumber: e.countryEntryNumber,
              name: e.name,
              code: e.code,
              latitude: e.latitude,
              longitude: e.longitude,
            ),
          )
          .toList();
    } catch (error) {
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCountryDepartment() async {
    isLoading = true;
    notifyListeners();

    try {
      final entities = await repository.getAll();
      countryDepartmentList = entities
          .map(
            (e) => CountryDepartmentModel(
              countryDepartmentId: e.countryDepartmentId ?? 0,
              countryId: e.countryId,
              countryEntryNumber: e.countryEntryNumber,
              name: e.name,
              code: e.code,
              latitude: e.latitude,
              longitude: e.longitude,
            ),
          )
          .toList();
    } catch (error) {
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    countryDepartmentList = [];
    notifyListeners();
  }
}
