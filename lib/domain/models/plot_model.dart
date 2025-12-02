class PlotModel {
  final int plotId;
  final double latitude;
  final double longitude;
  final String name;
  final double plantingArea;
  final int unitOfMeasurement;
  final int tenure;
  final int departmentId;
  final int countryId;
  final int userId;
  final String uuid;

  PlotModel({
    required this.plotId,
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.plantingArea,
    required this.unitOfMeasurement,
    required this.tenure,
    required this.departmentId,
    required this.countryId,
    required this.userId,
    required this.uuid,
  });

  factory PlotModel.fromJson(Map<String, dynamic> json) => PlotModel(
    plotId: json["plotId"] ?? 0,
    latitude: json["latitude"] ?? 0.0,
    longitude: json["longitude"] ?? 0.0,
    name: json["name"] ?? "",
    plantingArea: json["plantingArea"] ?? 0.0,
    unitOfMeasurement: json["unitOfMeasurement"] ?? 0,
    tenure: json["tenure"] ?? 0,
    departmentId: json["departmentId"] ?? 1,
    countryId: json["countryId"] ?? 1,
    userId: json["userId"] ?? 1,
    uuid: json["uuid"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "plotId": plotId,
    "latitude": latitude,
    "longitude": longitude,
    "name": name,
    "plantingArea": plantingArea,
    "unitOfMeasurement": unitOfMeasurement,
    "tenure": tenure,
    "departmentId": departmentId,
    "countryId": countryId,
    "userId": userId,
    "uuid": uuid,
  };
}
