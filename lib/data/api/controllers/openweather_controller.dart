import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_weather_response.dart';

class OpenWeatherController {
  final Dio dio;

  OpenWeatherController({required this.dio});

  Future<FarmWeatherResponse> getFarmWeather(int farmId) async {
    try {
      final response = await dio.get(
        '/openweather/getFarmWeather/$farmId',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      return FarmWeatherResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception("Failed to insert farm (HTTP $status): ${error.message}");
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }
}
