class ForecastThreeMonthResponse {
  final bool success;
  final ForecastThreeMonthDataResponse data;
  final int? errorCode;

  ForecastThreeMonthResponse({
    required this.success,
    required this.data,
    this.errorCode,
  });

  factory ForecastThreeMonthResponse.fromJson(Map<String, dynamic> json) =>
      ForecastThreeMonthResponse(
        success: json['success'],
        data: ForecastThreeMonthDataResponse.fromJson(json['data']),
        errorCode: json['errorCode'],
      );

  Map<String, dynamic> toJson() => {
        'success': success,
        'data': data.toJson(),
        'errorCode': errorCode,
      };
}

class ForecastThreeMonthDataResponse {
  final RainThreeMonthResponse rain;
  final TemperatureThreeMonthResponse temperature;
  final HumidityThreeMonthResponse humidity;

  /// Used by the charts section
  final ForecastThreeMonthChartsResponse charts;

  /// Optional but useful for the “Period analyzed / start / end” card
  final int year;
  final int startMonth;
  final int endMonth;

  ForecastThreeMonthDataResponse({
    required this.rain,
    required this.temperature,
    required this.humidity,
    required this.charts,
    required this.year,
    required this.startMonth,
    required this.endMonth,
  });

  factory ForecastThreeMonthDataResponse.fromJson(Map<String, dynamic> json) =>
      ForecastThreeMonthDataResponse(
        rain: RainThreeMonthResponse.fromJson(json['rain']),
        temperature: TemperatureThreeMonthResponse.fromJson(json['temperature']),
        humidity: HumidityThreeMonthResponse.fromJson(json['humidity']),
        charts: ForecastThreeMonthChartsResponse.fromJson(json['charts']),
        year: json['year'],
        startMonth: json['startMonth'],
        endMonth: json['endMonth'],
      );

  Map<String, dynamic> toJson() => {
        'rain': rain.toJson(),
        'temperature': temperature.toJson(),
        'humidity': humidity.toJson(),
        'charts': charts.toJson(),
        'year': year,
        'startMonth': startMonth,
        'endMonth': endMonth,
      };
}

class RainThreeMonthResponse {
  final num accumulated;
  final num minPerMonth;
  final num maxPerMonth;

  RainThreeMonthResponse({
    required this.accumulated,
    required this.minPerMonth,
    required this.maxPerMonth,
  });

  factory RainThreeMonthResponse.fromJson(Map<String, dynamic> json) =>
      RainThreeMonthResponse(
        accumulated: json['accumulated'],
        minPerMonth: json['minPerMonth'],
        maxPerMonth: json['maxPerMonth'],
      );

  Map<String, dynamic> toJson() => {
        'accumulated': accumulated,
        'minPerMonth': minPerMonth,
        'maxPerMonth': maxPerMonth,
      };
}

class TemperatureThreeMonthResponse {
  final num mean;
  final num min;
  final num max;

  final num soilMean;
  final num soilMin;
  final num soilMax;

  TemperatureThreeMonthResponse({
    required this.mean,
    required this.min,
    required this.max,
    required this.soilMean,
    required this.soilMin,
    required this.soilMax,
  });

  factory TemperatureThreeMonthResponse.fromJson(Map<String, dynamic> json) =>
      TemperatureThreeMonthResponse(
        mean: json['mean'],
        min: json['min'],
        max: json['max'],
        soilMean: json['soilMean'],
        soilMin: json['soilMin'],
        soilMax: json['soilMax'],
      );

  Map<String, dynamic> toJson() => {
        'mean': mean,
        'min': min,
        'max': max,
        'soilMean': soilMean,
        'soilMin': soilMin,
        'soilMax': soilMax,
      };
}

class HumidityThreeMonthResponse {
  final num mean;
  final num min;
  final num max;

  final num soilMean;
  final num soilMin;
  final num soilMax;

  HumidityThreeMonthResponse({
    required this.mean,
    required this.min,
    required this.max,
    required this.soilMean,
    required this.soilMin,
    required this.soilMax,
  });

  factory HumidityThreeMonthResponse.fromJson(Map<String, dynamic> json) =>
      HumidityThreeMonthResponse(
        mean: json['mean'],
        min: json['min'],
        max: json['max'],
        soilMean: json['soilMean'],
        soilMin: json['soilMin'],
        soilMax: json['soilMax'],
      );

  Map<String, dynamic> toJson() => {
        'mean': mean,
        'min': min,
        'max': max,
        'soilMean': soilMean,
        'soilMin': soilMin,
        'soilMax': soilMax,
      };
}

/// Same structure you already use
class ChartSeriesResponse {
  final String name;
  final List<num> values;

  ChartSeriesResponse({required this.name, required this.values});

  factory ChartSeriesResponse.fromJson(Map<String, dynamic> json) =>
      ChartSeriesResponse(
        name: json['name'],
        values: List<num>.from(json['values']),
      );

  Map<String, dynamic> toJson() => {'name': name, 'values': values};
}

class CategoryChartResponse {
  final List<String> categories;
  final List<ChartSeriesResponse> series;

  CategoryChartResponse({required this.categories, required this.series});

  factory CategoryChartResponse.fromJson(Map<String, dynamic> json) =>
      CategoryChartResponse(
        categories: List<String>.from(json['categories']),
        series: (json['series'] as List)
            .map((e) => ChartSeriesResponse.fromJson(e))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'categories': categories,
        'series': series.map((e) => e.toJson()).toList(),
      };
}

class ForecastThreeMonthChartsResponse {
  /// Bar chart
  final CategoryChartResponse precipitation;

  /// Line chart (use series like mean/min/max or just mean)
  final CategoryChartResponse temperature;

  /// Line chart
  final CategoryChartResponse soilTemperature;

  /// Bar chart (YES, this is the “soilMoisture” you saw in your screenshots)
  final CategoryChartResponse soilMoisture;

  ForecastThreeMonthChartsResponse({
    required this.precipitation,
    required this.temperature,
    required this.soilTemperature,
    required this.soilMoisture,
  });

  factory ForecastThreeMonthChartsResponse.fromJson(Map<String, dynamic> json) =>
      ForecastThreeMonthChartsResponse(
        precipitation: CategoryChartResponse.fromJson(json['precipitation']),
        temperature: CategoryChartResponse.fromJson(json['temperature']),
        soilTemperature: CategoryChartResponse.fromJson(json['soilTemperature']),
        soilMoisture: CategoryChartResponse.fromJson(json['soilMoisture']),
      );

  Map<String, dynamic> toJson() => {
        'precipitation': precipitation.toJson(),
        'temperature': temperature.toJson(),
        'soilTemperature': soilTemperature.toJson(),
        'soilMoisture': soilMoisture.toJson(),
      };
}
