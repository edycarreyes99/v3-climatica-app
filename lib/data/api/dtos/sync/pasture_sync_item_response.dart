class PastureSyncItemResponse {
  final int pastureId;
  final String name;
  final String scientificallyName;
  final String? code;
  final int pastureClassificationId;
  final int pastureCycleId;
  final String iconUrl;
  final String? thumbnail;
  final double minHarvestDay;
  final double maxHarvestDay;
  final double minCarryingCapacity;
  final double maxCarryingCapacity;
  final double minYield;
  final double maxYield;
  final double minTemp;
  final double maxTemp;
  final double minRh;
  final double maxRh;
  final double minPrecip;
  final double maxPrecip;
  final double minElev;
  final double maxElev;
  final bool status;

  PastureSyncItemResponse({
    required this.pastureId,
    required this.name,
    required this.scientificallyName,
    this.code,
    required this.pastureClassificationId,
    required this.pastureCycleId,
    required this.iconUrl,
    this.thumbnail,
    required this.minHarvestDay,
    required this.maxHarvestDay,
    required this.minCarryingCapacity,
    required this.maxCarryingCapacity,
    required this.minYield,
    required this.maxYield,
    required this.minTemp,
    required this.maxTemp,
    required this.minRh,
    required this.maxRh,
    required this.minPrecip,
    required this.maxPrecip,
    required this.minElev,
    required this.maxElev,
    required this.status,
  });

  factory PastureSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      PastureSyncItemResponse(
        pastureId: json['pastureId'] ?? 0,
        name: json['name'] ?? '',
        scientificallyName: json['scientificallyName'] ?? '',
        code: json['code'],
        pastureClassificationId: json['pastureClassificationId'] ?? 0,
        pastureCycleId: json['pastureCycleId'] ?? 0,
        iconUrl: json['iconUrl'] ?? '',
        status: json['status'] ?? false,
        thumbnail: json['thumbnail'],
        minHarvestDay: (json['minHarvestDay'] ?? 0).toDouble(),
        maxHarvestDay: (json['maxHarvestDay'] ?? 0).toDouble(),
        minCarryingCapacity: (json['minCarryingCapacity'] ?? 0).toDouble(),
        maxCarryingCapacity: (json['maxCarryingCapacity'] ?? 0).toDouble(),
        minYield: (json['minYield'] ?? 0).toDouble(),
        maxYield: (json['maxYield'] ?? 0).toDouble(),
        minTemp: (json['minTemp'] ?? 0).toDouble(),
        maxTemp: (json['maxTemp'] ?? 0).toDouble(),
        minRh: (json['minRh'] ?? 0).toDouble(),
        maxRh: (json['maxRh'] ?? 0).toDouble(),
        minPrecip: (json['minPrecip'] ?? 0).toDouble(),
        maxPrecip: (json['maxPrecip'] ?? 0).toDouble(),
        minElev: (json['minElev'] ?? 0).toDouble(),
        maxElev: (json['maxElev'] ?? 0).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'pastureId': pastureId,
        'name': name,
        'scientificallyName': scientificallyName,
        'code': code,
        'pastureClassificationId': pastureClassificationId,
        'pastureCycleId': pastureCycleId,
        'iconUrl': iconUrl,
        'status': status,
        'thumbnail': thumbnail,
        'minHarvestDay': minHarvestDay,
        'maxHarvestDay': maxHarvestDay,
        'minCarryingCapacity': minCarryingCapacity,
        'maxCarryingCapacity': maxCarryingCapacity,
        'minYield': minYield,
        'maxYield': maxYield,
        'minTemp': minTemp,
        'maxTemp': maxTemp,
        'minRh': minRh,
        'maxRh': maxRh,
        'minPrecip': minPrecip,
        'maxPrecip': maxPrecip,
        'minElev': minElev,
        'maxElev': maxElev,
      };
}
