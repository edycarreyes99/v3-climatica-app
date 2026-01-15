import 'package:v3_climatica_app/data/db/repositories/department_repository.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';

class DepartmentService {
  final DepartmentRepository repository;

  DepartmentService({
    required this.repository
  });

  List<DepartmentModel> departments = [];

  Future<List<DepartmentModel>> loadDepartments() async {
    try {
      final entities = await repository.getAll();
      return entities
          .map(
            (e) => DepartmentModel(
              departmentId: e.departmentId,
              countryId: e.countryId,
              name: e.name,
              code: e.code,
              latitude: e.latitude,
              longitude: e.longitude,
            ),
          )
          .toList();
    } catch (error) {
      rethrow;
    }
  }


  Future<DepartmentModel?> getDepartmentById(int departmentId) async {
    try {
      final entity = await repository.getById(departmentId);
      if (entity == null) return null;

      return DepartmentModel(
        departmentId: entity.departmentId,
        countryId: entity.countryId,
        name: entity.name,
        code: entity.code,
        latitude: entity.latitude,
        longitude: entity.longitude,
      );
    } catch (error) {
      rethrow;
    }
  }
}
