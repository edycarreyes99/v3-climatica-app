import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/data/api/controllers/openweather_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_weather_response.dart';
import 'package:v3_climatica_app/domain/models/farm_weather_model.dart';

class OpenweatherService extends ChangeNotifier {
  final OpenWeatherController openWeatherController;

  OpenweatherService({required this.openWeatherController});

  Future<FarmWeatherModel> getFarmWeather(int farmId) async {

    final FarmWeatherResponse response = await openWeatherController.getFarmWeather(farmId);
  
    FarmWeatherModel weatherModel = FarmWeatherModel(
      farmId: farmId,
      temperature: response.data?.temperature ?? 0.0,
      departmentName: response.data?.departamentName,
      icon: response.data?.icon,
    );
    return weatherModel;
  }
}
