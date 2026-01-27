class CropVarietyModel {
  final int cropVarietyId;
  final int cropId;
  final String name;
  final bool status;

  CropVarietyModel({
    required this.cropVarietyId,
    required this.cropId,
    required this.name,
    required this.status,
  });

  factory CropVarietyModel.fromJson(Map<String, dynamic> json) =>
      CropVarietyModel(
        cropVarietyId: json['cropVarietyId'] ?? 0,
        cropId: json['cropId'] ?? 0,
        name: json['name'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'cropVarietyId': cropVarietyId,
        'cropId': cropId,
        'name': name,
        'status': status,
      };
}
