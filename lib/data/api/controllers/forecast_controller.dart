import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/forecast/forecast_ten_day_response.dart';
import 'package:v3_climatica_app/data/api/dtos/forecast/forecast_three_moth_response.dart';

class ForecastController {
  final Dio dio;

  ForecastController({required this.dio});

  Future<ForecastTenDayResponse> getFarmTenDay(int farmId) async {
    try {
  
      final response = await dio.get(
        '/forecast/getFarmTenDay/$farmId',
        options: Options(headers: {'Accept': 'application/json'}),
      );

      return ForecastTenDayResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to fetch forecast ten day (HTTP $status): ${error.message}",
      );
    }
  }

  Future<ForecastThreeMonthResponse> getFarmThreeMonth(int farmId) async {
    try {
      final response = await dio.get(
        '/forecast/getFarmThreeMonth/$farmId',
        options: Options(headers: {'Accept': 'application/json'}),
      );

      return ForecastThreeMonthResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to fetch forecast three month (HTTP $status): ${error.message}",
      );
    }
  }
}
