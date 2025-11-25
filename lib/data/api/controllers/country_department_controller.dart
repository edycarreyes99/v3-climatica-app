import 'package:v3_climatica_app/data/api/dtos/country_department/country_department_response.dart';
import 'package:v3_climatica_app/data/api/services/country_department_service.dart';

class CountryDepartmentController {
  final CountryDepartmentService api;

  CountryDepartmentController({required this.api});

  Future<CountryDepartmentResponse> syncCountryDepartment() async {
    try {
      final result = await api.syncCountryDepartment();
      return result;
    } catch (e) {
      rethrow;
    }
  }
}
