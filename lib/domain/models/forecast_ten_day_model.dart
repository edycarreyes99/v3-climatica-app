import 'package:v3_climatica_app/domain/models/category_chart_model.dart';

class ForecastTenDayModel {
  final RainTenDayModel rain;
  final TemperatureTenDayModel temperature;
  final HumidityTenDayModel humidity;
  final ForecastTenDayChartsModel charts;

  ForecastTenDayModel({
    required this.rain,
    required this.temperature,
    required this.humidity,
    required this.charts,
  });
}

class RainTenDayModel {
  final num accumulated;
  final num min;
  final num max;

  RainTenDayModel({
    required this.accumulated,
    required this.min,
    required this.max,
  });
}

class TemperatureTenDayModel {
  final num mean;
  final num min;
  final num max;
  final num dewPoint;
  final num soil;

  TemperatureTenDayModel({
    required this.mean,
    required this.min,
    required this.max,
    required this.dewPoint,
    required this.soil,
  });
}

class HumidityTenDayModel {
  final num mean;
  final num min;
  final num max;
  final num soil;

  HumidityTenDayModel({
    required this.mean,
    required this.min,
    required this.max,
    required this.soil,
  });
}

class ForecastTenDayChartsModel {
  final CategoryChartModel precipitationAccumulated;
  final CategoryChartModel precipitationProbability;

  final CategoryChartModel temperature; // mean/min/max series
  final CategoryChartModel humidity; // mean/min/max series

  final CategoryChartModel soilMoisture;
  final CategoryChartModel soilTemperature;

  final WindBurstChartModel windGust;

  ForecastTenDayChartsModel({
    required this.precipitationAccumulated,
    required this.precipitationProbability,
    required this.temperature,
    required this.humidity,
    required this.soilMoisture,
    required this.soilTemperature,
    required this.windGust,
  });
}

class WindBurstChartModel {
  final List<String> categories;
  final List<PolarPointModel> wind;
  final List<PolarPointModel> gust;
  final List<String> cardinals;

  WindBurstChartModel({
    required this.categories,
    required this.wind,
    required this.gust,
    required this.cardinals,
  });
}

class PolarPointModel {
  final String name; // "O", "NO",
  final num value;

  PolarPointModel({required this.name, required this.value});
}
