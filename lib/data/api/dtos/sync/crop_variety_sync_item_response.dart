class CropVarietySyncItemResponse {
  final int cropVarietyId;
  final int cropId;
  final String name;
  final bool status;

  CropVarietySyncItemResponse({
    required this.cropVarietyId,
    required this.cropId,
    required this.name,
    required this.status,
  });

  factory CropVarietySyncItemResponse.fromJson(Map<String, dynamic> json) =>
      CropVarietySyncItemResponse(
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
