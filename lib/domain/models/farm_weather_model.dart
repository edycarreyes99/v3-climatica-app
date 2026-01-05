class FarmWeatherModel {
  final int farmId;
  final double temperature;
  final String? description;
  final String? icon;

  FarmWeatherModel({
    required this.farmId,
    required this.temperature,
    required this.description,
    required this.icon,
  });
}
