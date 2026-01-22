import 'package:v3_climatica_app/data/api/dtos/forecast/forecast_ten_day_response.dart';
class ForecastThreeMonthResponse {
  final bool success;
  final ForecastThreeMonthDataResponse? data;
  final int? errorCode;

  ForecastThreeMonthResponse({
    required this.success,
    required this.data,
    this.errorCode,
  });

  factory ForecastThreeMonthResponse.fromJson(Map<String, dynamic> json) =>
      ForecastThreeMonthResponse(
        success: json['success'] ?? false,
        data: json['data'] != null
            ? ForecastThreeMonthDataResponse.fromJson(json['data'])
            : null,
        errorCode: json['errorCode'],
      );
}

class ForecastThreeMonthDataResponse {
  final RainThreeMonthResponse rain;
  final TemperatureThreeMonthResponse temperature;
  final HumidityThreeMonthResponse humidity;
  final ForecastThreeMonthChartsResponse charts;

  ForecastThreeMonthDataResponse({
    required this.rain,
    required this.temperature,
    required this.humidity,
    required this.charts,
  });

  factory ForecastThreeMonthDataResponse.fromJson(Map<String, dynamic> json) =>
      ForecastThreeMonthDataResponse(
        rain: RainThreeMonthResponse.fromJson(json['rain'] ?? {}),
        temperature:
            TemperatureThreeMonthResponse.fromJson(json['temperature'] ?? {}),
        humidity:
            HumidityThreeMonthResponse.fromJson(json['humidity'] ?? {}),
        charts:
            ForecastThreeMonthChartsResponse.fromJson(json['charts'] ?? {}),
      );
}


class ForecastThreeMonthChartsResponse {
  final CategoryChartResponse precipitation;
  final CategoryChartResponse meanTemperature;
  final CategoryChartResponse surfaceTemperature;
  final CategoryChartResponse soilMoisture;

  ForecastThreeMonthChartsResponse({
    required this.precipitation,
    required this.meanTemperature,
    required this.surfaceTemperature,
    required this.soilMoisture,
  });

  factory ForecastThreeMonthChartsResponse.fromJson(Map<String, dynamic> json) =>
      ForecastThreeMonthChartsResponse(
        precipitation: CategoryChartResponse.fromJson(json['precipitation']),
        meanTemperature: CategoryChartResponse.fromJson(json['meanTemperature']),
        surfaceTemperature:
            CategoryChartResponse.fromJson(json['surfaceTemperature']),
        soilMoisture: CategoryChartResponse.fromJson(json['soilMoisture']),
      );

  Map<String, dynamic> toJson() => {
        'precipitation': precipitation.toJson(),
        'meanTemperature': meanTemperature.toJson(),
        'surfaceTemperature': surfaceTemperature.toJson(),
        'soilMoisture': soilMoisture.toJson(),
      };
}


class TemperatureSoilThreeMonthResponse {
  final num mean;
  final num min;
  final num max;

  TemperatureSoilThreeMonthResponse({
    required this.mean,
    required this.min,
    required this.max,
  });

  factory TemperatureSoilThreeMonthResponse.fromJson(
          Map<String, dynamic> json) =>
      TemperatureSoilThreeMonthResponse(
        mean: json['mean'],
        min: json['min'],
        max: json['max'],
      );

  Map<String, dynamic> toJson() => {
        'mean': mean,
        'min': min,
        'max': max,
      };
}

class TemperatureThreeMonthResponse {
  final num mean;
  final num min;
  final num max;
  final TemperatureSoilThreeMonthResponse soil;

  TemperatureThreeMonthResponse({
    required this.mean,
    required this.min,
    required this.max,
    required this.soil,
  });

  factory TemperatureThreeMonthResponse.fromJson(Map<String, dynamic> json) =>
      TemperatureThreeMonthResponse(
        mean: json['mean'],
        min: json['min'],
        max: json['max'],
        soil: TemperatureSoilThreeMonthResponse.fromJson(json['soil']),
      );

  Map<String, dynamic> toJson() => {
        'mean': mean,
        'min': min,
        'max': max,
        'soil': soil.toJson(),
      };
}

class RainThreeMonthResponse {
  final num accumulated;
  final num min;
  final num max;

  RainThreeMonthResponse({
    required this.accumulated,
    required this.min,
    required this.max,
  });

  factory RainThreeMonthResponse.fromJson(Map<String, dynamic> json) =>
      RainThreeMonthResponse(
        accumulated: json['accumulated'],
        min: json['min'],
        max: json['max'],
      );

  Map<String, dynamic> toJson() => {
        'accumulated': accumulated,
        'min': min,
        'max': max,
      };
}

class HumiditySoilThreeMonthResponse {
  final num mean;
  final num min;
  final num max;

  HumiditySoilThreeMonthResponse({
    required this.mean,
    required this.min,
    required this.max,
  });

  factory HumiditySoilThreeMonthResponse.fromJson(Map<String, dynamic> json) =>
      HumiditySoilThreeMonthResponse(
        mean: json['mean'],
        min: json['min'],
        max: json['max'],
      );

  Map<String, dynamic> toJson() => {
        'mean': mean,
        'min': min,
        'max': max,
      };
}

class HumidityThreeMonthResponse {
  final num mean;
  final num min;
  final num max;
  final HumiditySoilThreeMonthResponse soil;

  HumidityThreeMonthResponse({
    required this.mean,
    required this.min,
    required this.max,
    required this.soil,
  });

  factory HumidityThreeMonthResponse.fromJson(Map<String, dynamic> json) =>
      HumidityThreeMonthResponse(
        mean: json['mean'],
        min: json['min'],
        max: json['max'],
        soil: HumiditySoilThreeMonthResponse.fromJson(json['soil']),
      );

  Map<String, dynamic> toJson() => {
        'mean': mean,
        'min': min,
        'max': max,
        'soil': soil.toJson(),
      };
}
