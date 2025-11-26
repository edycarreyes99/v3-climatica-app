import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/department/department_response.dart';

class DepartmentService {
  final Dio dio;

  DepartmentService({required this.dio});

  Future<dynamic> syncDepartment() async {
    try {
      final response = await dio.get(
        '/department/syncDepartment',
        options: Options(headers: {'Accept': 'application/json'}),
      );

      return DepartmentResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Country department sync failed (HTTP $status): ${e.message}');
    }catch (e){
      throw Exception('Parsing failed: $e');
    }
  }
}
