class CropSyncItemResponse {
  final int cropId;
  final String name;
  final String scientificallyName;
  final String iconUrl;
  final String? homologation;
  final double minTemp;
  final double maxTemp;
  final double minRh;
  final double maxRh;
  final double minPrecip;
  final double maxPrecip;
  final double minElev;
  final double maxElev;
  final double minSlope;
  final double maxSlope;
  final double minSoilDepth;
  final int cultivationFrequencyId;
  final bool status;
  final String? thumbnail;

  CropSyncItemResponse({
    required this.cropId,
    required this.name,
    required this.homologation,
    required this.iconUrl,
    required this.status,
    required this.scientificallyName,
    required this.minTemp,
    required this.maxTemp,
    required this.minRh,
    required this.maxRh,
    required this.minPrecip,
    required this.maxPrecip,
    required this.minElev,
    required this.maxElev,
    required this.minSlope,
    required this.maxSlope,
    required this.minSoilDepth,
    required this.cultivationFrequencyId,
    this.thumbnail,
  });

  factory CropSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return CropSyncItemResponse(
      cropId: json["cropId"] ?? 0,
      name: json["name"] ?? "",
      iconUrl: json["iconUrl"] ?? "",
      homologation: json["homologation"] ?? "",
      status: json["status"] ?? false,
      scientificallyName: json['scientificallyName'] ?? "",
      minTemp: double.parse(json["minTemp"].toString()),
      maxTemp: double.parse(json["maxTemp"].toString()),
      minRh: double.parse(json["minRh"].toString()),
      maxRh: double.parse(json["maxRh"].toString()),
      minPrecip: double.parse(json["minPrecip"].toString()),
      maxPrecip: double.parse(json["maxPrecip"].toString()),
      minElev: double.parse(json["minElev"].toString()),
      maxElev: double.parse(json["maxElev"].toString()),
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
      "homologation": homologation,
      "status": status,
      "scientificallyName": scientificallyName,
      "minTemp": minTemp,
      "maxTemp": maxTemp,
      "minRh": minRh,
      "maxRh": maxRh,
      "minPrecip": minPrecip,
      "maxPrecip": maxPrecip,
      "minElev": minElev,
      "maxElev": maxElev,
      "minSlope": minSlope,
      "maxSlope": maxSlope,
      "minSoilDepth": minSoilDepth,
      "cultivationFrequencyId": cultivationFrequencyId,
      'thumbnail': thumbnail,
    };
  }
}
