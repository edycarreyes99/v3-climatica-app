class CropModel {
  final int cropId;
  final String name;
  final String scientificallyName;
  final String iconUrl;
  final double minTemp;
  final double maxTemp;
  final double minRh;
  final double maxRh;
  final double minPrecipitation;
  final double maxPrecipitation;
  final double minElevation;
  final double maxElevation;
  final double minSlope;
  final double maxSlope;
  final double minSoilDepth;
  final String? homologation;
  final bool status;
  final String? thumbnail;
  final int cultivationFrequencyId;

  CropModel({
    required this.cropId,
    required this.name,
    required this.scientificallyName,
    required this.iconUrl,
    required this.homologation,
    required this.status,
    required this.minTemp,
    required this.maxTemp,
    required this.minRh,
    required this.maxRh,
    required this.minPrecipitation,
    required this.maxPrecipitation,
    required this.minElevation,
    required this.maxElevation,
    required this.minSlope,
    required this.maxSlope,
    required this.minSoilDepth,
    required this.cultivationFrequencyId,
    this.thumbnail,
  });

  factory CropModel.fromJson(Map<String, dynamic> json) {
    return CropModel(
      cropId: json["cropId"] ?? 0,
      name: json["name"] ?? "",
      iconUrl: json["iconUrl"] ?? "",
      homologation: json["homologation"] ?? "",
      status: json["status"] ?? false,
      scientificallyName: json['scientificallyName'] ?? '',
      minTemp: double.parse(json["minTemp"].toString()),
      maxTemp: double.parse(json["maxTemp"].toString()),
      minRh: double.parse(json["minRh"].toString()),
      maxRh: double.parse(json["maxRh"].toString()),
      minPrecipitation: double.parse(json["minPrecip"].toString()),
      maxPrecipitation: double.parse(json["maxPrecip"].toString()),
      minElevation: double.parse(json["minElev"].toString()),
      maxElevation: double.parse(json["maxElev"].toString()),
      minSlope: double.parse(json["minSlope"].toString()),
      maxSlope: double.parse(json["maxSlope"].toString()),
      minSoilDepth: double.parse(json["minSoilDepth"].toString()),
      cultivationFrequencyId: json["cultivationFrecuencyId"] ?? 0,
      thumbnail: json['thumbnail'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "cropId": cropId,
      "name": name,
      "iconUrl": iconUrl,
      "status": status,
      "scientificallyName": scientificallyName,
      "minTemp": minTemp,
      "maxTemp": maxTemp,
      "minRh": minRh,
      "maxRh": maxRh,
      "minPrecip": minPrecipitation,
      "maxPrecip": maxPrecipitation,
      "minElev": minElevation,
      "maxElev": maxElevation,
      "minSlope": minSlope,
      "maxSlope": maxSlope,
      "minSoilDepth": minSoilDepth,
      "cultivationFrecuencyId": cultivationFrequencyId,
      'thumbnail': thumbnail,
      "homologation": homologation,
    };
  }
}
