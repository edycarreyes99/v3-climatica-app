import 'package:v3_climatica_app/data/api/dtos/department/department_response.dart';
import 'package:v3_climatica_app/data/api/services/department_service.dart';

class DepartmentController {
  final DepartmentService api;

  DepartmentController({required this.api});

  Future<DepartmentResponse> syncCountryDepartment() async {
    try {
      final result = await api.syncDepartment();
      return result;
    } catch (e) {
      rethrow;
    }
  }
}
