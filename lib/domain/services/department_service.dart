import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/entities/department_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/department_repository.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';

class DepartmentService extends ChangeNotifier {
  final DepartmentRepository repository;

  DepartmentService({
    required this.repository
  });

  List<DepartmentModel> departmentList = [];
  bool isLoading = false;

  Future<List<DepartmentModel>> loadDepartments() async {
    isLoading = true;
    notifyListeners();

    try {
      final entities = await repository.getAll();
      return entities
          .map(
            (e) => DepartmentModel(
              departmentId: e.departmentId ?? 0,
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
    departmentList = [];
    notifyListeners();
  }
}
