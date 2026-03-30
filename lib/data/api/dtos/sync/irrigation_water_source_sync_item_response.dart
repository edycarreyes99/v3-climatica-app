class IrrigationWaterSourceSyncItemResponse {
  final int irrigationWaterSourceId;
  final String name;
  final String description;
  final bool status;

  IrrigationWaterSourceSyncItemResponse({
    required this.irrigationWaterSourceId,
    required this.name,
    required this.description,
    required this.status,
  });

  factory IrrigationWaterSourceSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      IrrigationWaterSourceSyncItemResponse(
        irrigationWaterSourceId: json['irrigationWaterSourceId'] ?? 0,
        name: json['name'] ?? '',
        description: json['description'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'irrigationWaterSourceId': irrigationWaterSourceId,
    'name': name,
    'description': description,
    'status': status,
  };
}
