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
  final String? description;
  final String? icon;

  FarmWeatherData({required this.temperature, this.description, this.icon});

  factory FarmWeatherData.fromJson(Map<String, dynamic> json) =>
      FarmWeatherData(
        temperature: (json['temperature'] as num).toDouble(),
        description: json['description'],
        icon: json['icon'],
      );

  Map<String, dynamic> toJson() => {
    'temperature': temperature,
    'description': description,
    'icon': icon,
  };
}
