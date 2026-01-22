class ForecastTenDayResponse {
  final bool success;
  final ForecastTenDayDataResponse data;
  final int? errorCode;

  ForecastTenDayResponse({
    required this.success,
    required this.data,
    this.errorCode,
  });

  factory ForecastTenDayResponse.fromJson(Map<String, dynamic> json) =>
      ForecastTenDayResponse(
        success: json['success'],
        data: ForecastTenDayDataResponse.fromJson(json['data']),
        errorCode: json['errorCode'],
      );

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data.toJson(),
    'errorCode': errorCode,
  };
}

class ForecastTenDayDataResponse {
  final RainTenDayResponse rain;
  final TemperatureTenDayResponse temperature;
  final HumidityTenDayResponse humidity;
  final ForecastTenDayChartsResponse charts;

  ForecastTenDayDataResponse({
    required this.rain,
    required this.temperature,
    required this.humidity,
    required this.charts,
  });

  factory ForecastTenDayDataResponse.fromJson(Map<String, dynamic> json) =>
      ForecastTenDayDataResponse(
        rain: RainTenDayResponse.fromJson(json['rain']),
        temperature: TemperatureTenDayResponse.fromJson(json['temperature']),
        humidity: HumidityTenDayResponse.fromJson(json['humidity']),
        charts: ForecastTenDayChartsResponse.fromJson(json['charts']),
      );

  Map<String, dynamic> toJson() => {
    'rain': rain.toJson(),
    'temperature': temperature.toJson(),
    'humidity': humidity.toJson(),
    'charts': charts.toJson(),
  };
}

class RainTenDayResponse {
  final num accumulated;
  final num min;
  final num max;

  RainTenDayResponse({
    required this.accumulated,
    required this.min,
    required this.max,
  });

  factory RainTenDayResponse.fromJson(Map<String, dynamic> json) =>
      RainTenDayResponse(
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

class TemperatureTenDayResponse {
  final num mean;
  final num min;
  final num max;
  final num dewPoint;
  final num soil;

  TemperatureTenDayResponse({
    required this.mean,
    required this.min,
    required this.max,
    required this.dewPoint,
    required this.soil,
  });

  factory TemperatureTenDayResponse.fromJson(Map<String, dynamic> json) =>
      TemperatureTenDayResponse(
        mean: json['mean'],
        min: json['min'],
        max: json['max'],
        dewPoint: json['dewPoint'],
        soil: json['soil'],
      );

  Map<String, dynamic> toJson() => {
    'mean': mean,
    'min': min,
    'max': max,
    'dewPoint': dewPoint,
    'soil': soil,
  };
}

class HumidityTenDayResponse {
  final num mean;
  final num min;
  final num max;
  final num soil;

  HumidityTenDayResponse({
    required this.mean,
    required this.min,
    required this.max,
    required this.soil,
  });

  factory HumidityTenDayResponse.fromJson(Map<String, dynamic> json) =>
      HumidityTenDayResponse(
        mean: json['mean'],
        min: json['min'],
        max: json['max'],
        soil: json['soil'],
      );

  Map<String, dynamic> toJson() => {
    'mean': mean,
    'min': min,
    'max': max,
    'soil': soil,
  };
}

class ForecastTenDayChartsResponse {
  final CategoryChartResponse precipitationAccumulated;
  final CategoryChartResponse precipitationProbability;

  final CategoryChartResponse temperature;
  final CategoryChartResponse humidity;

  final CategoryChartResponse soilMoisture;
  final CategoryChartResponse soilTemperature;

  final WindBurstChartResponse windGust;

  ForecastTenDayChartsResponse({
    required this.precipitationAccumulated,
    required this.precipitationProbability,
    required this.temperature,
    required this.humidity,
    required this.soilMoisture,
    required this.soilTemperature,
    required this.windGust,
  });

  factory ForecastTenDayChartsResponse.fromJson(Map<String, dynamic> json) =>
      ForecastTenDayChartsResponse(
        precipitationAccumulated: CategoryChartResponse.fromJson(
          json['precipitationAccumulated'],
        ),
        precipitationProbability: CategoryChartResponse.fromJson(
          json['precipitationProbability'],
        ),
        temperature: CategoryChartResponse.fromJson(json['temperature']),
        humidity: CategoryChartResponse.fromJson(json['humidity']),
        soilMoisture: CategoryChartResponse.fromJson(json['soilMoisture']),
        soilTemperature: CategoryChartResponse.fromJson(
          json['soilTemperature'],
        ),
        windGust: WindBurstChartResponse.fromJson(json['windGust']),
      );

  Map<String, dynamic> toJson() => {
    'precipitationAccumulated': precipitationAccumulated.toJson(),
    'precipitationProbability': precipitationProbability.toJson(),
    'temperature': temperature.toJson(),
    'humidity': humidity.toJson(),
    'soilMoisture': soilMoisture.toJson(),
    'soilTemperature': soilTemperature.toJson(),
    'windGust': windGust.toJson(),
  };
}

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

class PolarPointResponse {
  final String name;
  final num value;

  PolarPointResponse({required this.name, required this.value});

  factory PolarPointResponse.fromJson(Map<String, dynamic> json) =>
      PolarPointResponse(name: json['name'], value: json['value']);

  Map<String, dynamic> toJson() => {'name': name, 'value': value};
}

class WindBurstChartResponse {
  final List<String> categories;
  final List<PolarPointResponse> wind;
  final List<PolarPointResponse> gust;
  final List<String> cardinals;

  WindBurstChartResponse({
    required this.categories,
    required this.wind,
    required this.gust,
    required this.cardinals,
  });

  factory WindBurstChartResponse.fromJson(Map<String, dynamic> json) =>
      WindBurstChartResponse(
        categories: List<String>.from(json['categories']),
        wind: (json['wind'] as List)
            .map((e) => PolarPointResponse.fromJson(e))
            .toList(),
        gust: (json['gust'] as List)
            .map((e) => PolarPointResponse.fromJson(e))
            .toList(),
        cardinals: List<String>.from(json['cardinals']),
      );

  Map<String, dynamic> toJson() => {
    'categories': categories,
    'wind': wind.map((e) => e.toJson()).toList(),
    'gust': gust.map((e) => e.toJson()).toList(),
    'cardinals': cardinals,
  };
}
