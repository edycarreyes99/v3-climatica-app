import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/core/enums/forecast_error_code_enum.dart';
import 'package:v3_climatica_app/data/api/controllers/forecast_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/forecast/forecast_ten_day_response.dart';
import 'package:v3_climatica_app/data/api/dtos/forecast/forecast_three_moth_response.dart';
import 'package:v3_climatica_app/domain/models/category_chart_model.dart';
import 'package:v3_climatica_app/domain/models/forecast_ten_day_model.dart';
import 'package:v3_climatica_app/domain/models/forecast_three_month_model.dart';

class ForecastService extends ChangeNotifier {
  final ForecastController forecastController;

  ForecastService({required this.forecastController});

  Future<ForecastTenDayModel?> getFarmTenDay(int farmId) async {
    try {
      final ForecastTenDayResponse response = await forecastController
          .getFarmTenDay(farmId);

      if (!response.success) {
        throw Exception();
      }

      if (response.success &&
          response.errorCode != null &&
          response.errorCode == ForecastErrorCodeEnum.noDataTenDayFound.value) {
        return null;
      }

      final data = response.data!;
      return ForecastTenDayModel(
        rain: RainTenDayModel(
          accumulated: data.rain.accumulated,
          min: data.rain.min,
          max: data.rain.max,
        ),

        temperature: TemperatureTenDayModel(
          mean: data.temperature.mean,
          min: data.temperature.min,
          max: data.temperature.max,
          dewPoint: data.temperature.dewPoint,
          soil: data.temperature.soil,
        ),

        humidity: HumidityTenDayModel(
          mean: data.humidity.mean,
          min: data.humidity.min,
          max: data.humidity.max,
          soil: data.humidity.soil,
        ),

        charts: ForecastTenDayChartsModel(
          precipitationAccumulated: CategoryChartModel(
            categories: data.charts.precipitationAccumulated.categories,
            series: data.charts.precipitationAccumulated.series
                .map((s) => ChartSeriesModel(name: s.name, values: s.values))
                .toList(),
          ),

          precipitationProbability: CategoryChartModel(
            categories: data.charts.precipitationProbability.categories,
            series: data.charts.precipitationProbability.series
                .map((s) => ChartSeriesModel(name: s.name, values: s.values))
                .toList(),
          ),

          temperature: CategoryChartModel(
            categories: data.charts.temperature.categories,
            series: data.charts.temperature.series
                .map((s) => ChartSeriesModel(name: s.name, values: s.values))
                .toList(),
          ),

          humidity: CategoryChartModel(
            categories: data.charts.humidity.categories,
            series: data.charts.humidity.series
                .map((s) => ChartSeriesModel(name: s.name, values: s.values))
                .toList(),
          ),

          soilMoisture: CategoryChartModel(
            categories: data.charts.soilMoisture.categories,
            series: data.charts.soilMoisture.series
                .map((s) => ChartSeriesModel(name: s.name, values: s.values))
                .toList(),
          ),

          soilTemperature: CategoryChartModel(
            categories: data.charts.soilTemperature.categories,
            series: data.charts.soilTemperature.series
                .map((s) => ChartSeriesModel(name: s.name, values: s.values))
                .toList(),
          ),

          windGust: WindBurstChartModel(
            categories: data.charts.windGust.categories,
            cardinals: data.charts.windGust.cardinals,

            wind: data.charts.windGust.wind
                .map((e) => PolarPointModel(name: e.name, value: e.value))
                .toList(),

            gust: data.charts.windGust.gust
                .map((e) => PolarPointModel(name: e.name, value: e.value))
                .toList(),
          ),
        ),
      );
    } catch (error) {
      rethrow;
    }
  }

  Future<ForecastThreeMonthModel?> getFarmThreeMonth(int farmId) async {
    try {
      final ForecastThreeMonthResponse response = await forecastController
          .getFarmThreeMonth(farmId);

      if (!response.success) {
        throw Exception();
      }

      if (response.success &&
          response.errorCode != null &&
          response.errorCode ==
              ForecastErrorCodeEnum.noDataThreeMonthFound.value) {
        return null;
      }

      final data = response.data!;

      return ForecastThreeMonthModel(
        rain: RainThreeMonthModel(
          accumulated: data.rain.accumulated,
          minPerMonth: data.rain.min,
          maxPerMonth: data.rain.max,
        ),

        temperature: TemperatureThreeMonthModel(
          mean: data.temperature.mean,
          min: data.temperature.min,
          max: data.temperature.max,
          soilMean: data.temperature.soil.mean,
          soilMin: data.temperature.soil.min,
          soilMax: data.temperature.soil.max,
        ),

        humidity: HumidityThreeMonthModel(
          mean: data.humidity.mean,
          min: data.humidity.min,
          max: data.humidity.max,
          soilMean: data.humidity.soil.mean,
          soilMin: data.humidity.soil.min,
          soilMax: data.humidity.soil.max,
        ),

        charts: ForecastThreeMonthChartsModel(
          precipitation: CategoryChartModel(
            categories: data.charts.precipitation.categories,
            series: data.charts.precipitation.series
                .map((s) => ChartSeriesModel(name: s.name, values: s.values))
                .toList(),
          ),
          temperature: CategoryChartModel(
            categories: data.charts.meanTemperature.categories,
            series: data.charts.meanTemperature.series
                .map((s) => ChartSeriesModel(name: s.name, values: s.values))
                .toList(),
          ),
          soilTemperature: CategoryChartModel(
            categories: data.charts.surfaceTemperature.categories,
            series: data.charts.surfaceTemperature.series
                .map((s) => ChartSeriesModel(name: s.name, values: s.values))
                .toList(),
          ),
          soilMoisture: CategoryChartModel(
            categories: data.charts.soilMoisture.categories,
            series: data.charts.soilMoisture.series
                .map((s) => ChartSeriesModel(name: s.name, values: s.values))
                .toList(),
          ),
        ),
      );
    } catch (error) {
      rethrow;
    }
  }
}
