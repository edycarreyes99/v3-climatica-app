import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/data/api/controllers/forecast_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/forecast/forecast_ten_day_response.dart';
import 'package:v3_climatica_app/domain/models/category_chart_model.dart';
import 'package:v3_climatica_app/domain/models/forecast_ten_day_model.dart';

class ForecastService extends ChangeNotifier {
  final ForecastController forecastController;

  ForecastService({required this.forecastController});

  Future<ForecastTenDayModel> getFarmTenDay(int farmId) async {
    try {
      
      final ForecastTenDayResponse response = await forecastController
          .getFarmTenDay(farmId);

      return ForecastTenDayModel(
        rain: RainTenDayModel(
          accumulated: response.data.rain.accumulated,
          min: response.data.rain.min,
          max: response.data.rain.max,
        ),

        temperature: TemperatureTenDayModel(
          mean: response.data.temperature.mean,
          min: response.data.temperature.min,
          max: response.data.temperature.max,
          dewPoint: response.data.temperature.dewPoint,
          soil: response.data.temperature.soil,
        ),

        humidity: HumidityTenDayModel(
          mean: response.data.humidity.mean,
          min: response.data.humidity.min,
          max: response.data.humidity.max,
          soil: response.data.humidity.soil,
        ),

        charts: ForecastTenDayChartsModel(
          precipitationAccumulated: CategoryChartModel(
            categories:
                response.data.charts.precipitationAccumulated.categories,
            series: response.data.charts.precipitationAccumulated.series
                .map((s) => ChartSeriesModel(name: s.name, values: s.values))
                .toList(),
          ),

          precipitationProbability: CategoryChartModel(
            categories:
                response.data.charts.precipitationProbability.categories,
            series: response.data.charts.precipitationProbability.series
                .map((s) => ChartSeriesModel(name: s.name, values: s.values))
                .toList(),
          ),

          temperature: CategoryChartModel(
            categories: response.data.charts.temperature.categories,
            series: response.data.charts.temperature.series
                .map((s) => ChartSeriesModel(name: s.name, values: s.values))
                .toList(),
          ),

          humidity: CategoryChartModel(
            categories: response.data.charts.humidity.categories,
            series: response.data.charts.humidity.series
                .map((s) => ChartSeriesModel(name: s.name, values: s.values))
                .toList(),
          ),

          soilMoisture: CategoryChartModel(
            categories: response.data.charts.soilMoisture.categories,
            series: response.data.charts.soilMoisture.series
                .map((s) => ChartSeriesModel(name: s.name, values: s.values))
                .toList(),
          ),

          soilTemperature: CategoryChartModel(
            categories: response.data.charts.soilTemperature.categories,
            series: response.data.charts.soilTemperature.series
                .map((s) => ChartSeriesModel(name: s.name, values: s.values))
                .toList(),
          ),

          windGust: WindBurstChartModel(
            categories: response.data.charts.windGust.categories,
            cardinals: response.data.charts.windGust.cardinals,

            wind: response.data.charts.windGust.wind
                .map((e) => PolarPointModel(name: e.name, value: e.value))
                .toList(),

            gust: response.data.charts.windGust.gust
                .map((e) => PolarPointModel(name: e.name, value: e.value))
                .toList(),
          ),
        ),
      );
    } catch (error) {
      rethrow;
    }
  }
}
