class LivestockBirthWeightSyncItemResponse {
  final int livestockId;
  final int genderId;
  final double min;
  final double max;

  LivestockBirthWeightSyncItemResponse({
    required this.livestockId,
    required this.genderId,
    required this.min,
    required this.max,
  });

  factory LivestockBirthWeightSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      LivestockBirthWeightSyncItemResponse(
        livestockId: json['livestockId'] ?? 0,
        genderId: json['genderId'] ?? 0,
        min: (json['min'] ?? 0).toDouble(),
        max: (json['max'] ?? 0).toDouble(),
      );

  Map<String, dynamic> toJson() => {
    'livestockId': livestockId,
    'genderId': genderId,
    'min': min,
    'max': max,
  };
}
