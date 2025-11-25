import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/country_department/country_department_response.dart';

class CountryDepartmentService {
  final Dio dio;

  CountryDepartmentService({required this.dio});

  Future<dynamic> syncCountryDepartment() async {
    try {
      final response = await dio.get(
        '/countryDepartment/syncCountryDepartment',
        options: Options(headers: {'Accept': 'application/json'}),
      );

      return CountryDepartmentResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Country department sync failed (HTTP $status): ${e.message}');
    }catch (e){
      throw Exception('Parsing failed: $e');
    }
  }
}
