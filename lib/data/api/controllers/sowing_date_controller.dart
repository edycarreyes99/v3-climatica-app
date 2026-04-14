import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/sowing_date/sowing_date_get_sowing_dates_response.dart';

class SowingDateController {
  final Dio _dio;

  SowingDateController({required Dio dio}) : _dio = dio;

  Future<SowingDateGetSowingDatesResponse> getSowingDates({
    required int farmId,
    required int cropId,
    required int cropVarietyId,
  }) async {
    try {
      final response = await _dio.post(
        '/sowingDate/getSowingDates/',
        data: {
          'farmId': farmId,
          'cropId': cropId,
          'cropVarietyId': cropVarietyId,
        },
      );

      return SowingDateGetSowingDatesResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }
}
