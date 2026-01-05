import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/data/api/controllers/farm_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_weather_response.dart';
import 'package:v3_climatica_app/domain/models/farm_weather_model.dart';

class FarmWeatherService extends ChangeNotifier {
  final FarmController farmController;

  FarmWeatherService({required this.farmController});

  Future<FarmWeatherModel> weather(int farmId) async {
    final FarmWeatherResponse response = await farmController.weather(farmId);
  
    FarmWeatherModel weatherModel = FarmWeatherModel(
      farmId: farmId,
      temperature: response.data?.temperature ?? 0.0,
      description: response.data?.description,
      icon: response.data?.icon,
    );
    return weatherModel;
  }
}
