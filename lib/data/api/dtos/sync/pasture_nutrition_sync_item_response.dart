class PastureNutritionSyncItemResponse {
  final int pastureNutritionId;
  final int pastureId;
  final String description;
  final double min;
  final double max;
  final int position;

  PastureNutritionSyncItemResponse({
    required this.pastureNutritionId,
    required this.pastureId,
    required this.description,
    required this.min,
    required this.max,
    required this.position,
  });

  factory PastureNutritionSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      PastureNutritionSyncItemResponse(
        pastureNutritionId: json['pastureNutritionId'] ?? 0,
        pastureId: json['pastureId'] ?? 0,
        description: json['description'] ?? '',
        min: (json['min'] ?? 0).toDouble(),
        max: (json['max'] ?? 0).toDouble(),
        position: json['position'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
    'pastureNutritionId': pastureNutritionId,
    'pastureId': pastureId,
    'description': description,
    'min': min,
    'max': max,
    'position': position,
  };
}
