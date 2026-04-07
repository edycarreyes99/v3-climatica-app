import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/location/location_insert_dto.dart';
import 'package:v3_climatica_app/data/api/dtos/location/location_insert_response.dart';

class LocationController {
  final Dio _dio;

  LocationController({required Dio dio}) : _dio = dio;

  Future<LocationInsertResponse> insert(LocationInsertDto dto) async {
    try {
      final response = await _dio.post(
        '/location/insert/',
        data: dto.toJson(),
      );

      return LocationInsertResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }

  Future<void> delete(int locationId) async {
    try {
      await _dio.delete('/location/delete/$locationId');
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }
}
