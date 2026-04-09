import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/soil_descriptor/soil_descriptor_get_soil_description_response.dart';

class SoilDescriptorController {
  final Dio _dio;

  SoilDescriptorController({required Dio dio}) : _dio = dio;

  Future<SoilDescriptorGetSoilDescriptionResponse> getSoilDescription({
    int? farmId,
    int? locationId,
  }) async {
    try {
      final response = await _dio.post(
        '/soilDescriptor/getSoilDescription',
        data: {
          'farmId': farmId,
          'locationId': locationId,
        },
      );

      return SoilDescriptorGetSoilDescriptionResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }
}
