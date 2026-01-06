class FarmWeatherModel {
  final int farmId;
  final double temperature;
  final String? icon;
  final String? departmentName;

  FarmWeatherModel({
    required this.farmId,
    required this.temperature,
    required this.icon,
    required this.departmentName,
  });
}
