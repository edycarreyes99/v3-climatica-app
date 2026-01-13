class LivestockProductivitySyncItemResponse {
  final int livestockId;
  final int purposeId;
  final int measurementUnitId;
  final int genderId;
  final double min;
  final double max;

  LivestockProductivitySyncItemResponse({
    required this.livestockId,
    required this.purposeId,
    required this.measurementUnitId,
    required this.genderId,
    required this.min,
    required this.max,
  });

  factory LivestockProductivitySyncItemResponse.fromJson(Map<String, dynamic> json) =>
      LivestockProductivitySyncItemResponse(
        livestockId: json['livestockId'] ?? 0,
        purposeId: json['purposeId'] ?? 0,
        measurementUnitId: json['measurementUnitId'] ?? 0,
        genderId: json['genderId'] ?? 0,
        min: (json['min'] ?? 0).toDouble(),
        max: (json['max'] ?? 0).toDouble(),
      );

  Map<String, dynamic> toJson() => {
    'livestockId': livestockId,
    'purposeId': purposeId,
    'measurementUnitId': measurementUnitId,
    'genderId': genderId,
    'min': min,
    'max': max,
  };
}
