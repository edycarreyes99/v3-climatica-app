class FarmWeatherResponse {
  final bool success;
  final FarmWeatherData? data;
  final int? errorCode;

  FarmWeatherResponse({required this.success, this.data, this.errorCode});

  factory FarmWeatherResponse.fromJson(Map<String, dynamic> json) =>
      FarmWeatherResponse(
        success: json['success'],
        data: json['data'] != null
            ? FarmWeatherData.fromJson(json['data'])
            : null,
        errorCode: json['errorCode'],
      );
}

class FarmWeatherData {
  final double temperature;
  final String? icon;
  final String? departamentName;

  FarmWeatherData({required this.temperature, this.icon, this.departamentName});

  factory FarmWeatherData.fromJson(Map<String, dynamic> json) =>
      FarmWeatherData(
        temperature: (json['temperature'] as num).toDouble(),
        icon: json['icon'],
        departamentName: json['departamentName'],
      );

  Map<String, dynamic> toJson() => {
    'temperature': temperature,
    'icon': icon,
    'departamentName': departamentName,
  };
}
