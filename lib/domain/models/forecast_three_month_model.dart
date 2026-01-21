import 'package:v3_climatica_app/domain/models/category_chart_model.dart';

class ForecastThreeMonthModel {
  final RainThreeMonthModel rain;
  final TemperatureThreeMonthModel temperature;
  final HumidityThreeMonthModel humidity;
  final ForecastThreeMonthChartsModel charts;

  final int year;
  final int startMonth;
  final int endMonth;

  ForecastThreeMonthModel({
    required this.rain,
    required this.temperature,
    required this.humidity,
    required this.charts,
    required this.year,
    required this.startMonth,
    required this.endMonth,
  });
}

class RainThreeMonthModel {
  final num accumulated;
  final num minPerMonth;
  final num maxPerMonth;

  RainThreeMonthModel({
    required this.accumulated,
    required this.minPerMonth,
    required this.maxPerMonth,
  });
}

class TemperatureThreeMonthModel {
  final num mean;
  final num min;
  final num max;

  final num soilMean;
  final num soilMin;
  final num soilMax;

  TemperatureThreeMonthModel({
    required this.mean,
    required this.min,
    required this.max,
    required this.soilMean,
    required this.soilMin,
    required this.soilMax,
  });
}

class HumidityThreeMonthModel {
  final num mean;
  final num min;
  final num max;

  final num soilMean;
  final num soilMin;
  final num soilMax;

  HumidityThreeMonthModel({
    required this.mean,
    required this.min,
    required this.max,
    required this.soilMean,
    required this.soilMin,
    required this.soilMax,
  });
}

class ForecastThreeMonthChartsModel {
  final CategoryChartModel precipitation;
  final CategoryChartModel temperature;
  final CategoryChartModel soilTemperature;

  /// This is used as a BAR chart in your screenshots
  final CategoryChartModel soilMoisture;

  ForecastThreeMonthChartsModel({
    required this.precipitation,
    required this.temperature,
    required this.soilTemperature,
    required this.soilMoisture,
  });
}
