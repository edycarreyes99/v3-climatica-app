class StageModel {
  final int stageId;
  final String name;
  final bool status;

  StageModel({
    required this.stageId,
    required this.name,
    required this.status,
  });

  factory StageModel.fromJson(Map<String, dynamic> json) => StageModel(
        stageId: json['stageId'] ?? 0,
        name: json['name'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'stageId': stageId,
        'name': name,
        'status': status,
      };
}
