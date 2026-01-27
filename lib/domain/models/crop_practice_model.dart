class CropPracticeModel {
  final int cropPracticeId;
  final int cropId;
  final int stageId;
  final int position;
  final String description;

  CropPracticeModel({
    required this.cropPracticeId,
    required this.cropId,
    required this.stageId,
    required this.position,
    required this.description,
  });

  factory CropPracticeModel.fromJson(Map<String, dynamic> json) =>
      CropPracticeModel(
        cropPracticeId: json['cropPracticeId'] ?? 0,
        cropId: json['cropId'] ?? 0,
        stageId: json['stageId'] ?? 0,
        position: json['position'] ?? 0,
        description: json['description'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'cropPracticeId': cropPracticeId,
        'cropId': cropId,
        'stageId': stageId,
        'position': position,
        'description': description,
      };
}
