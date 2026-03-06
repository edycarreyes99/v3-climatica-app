class AchievementModel {
  final int achievementId;
  final String name;
  final int achievementTypeId;

  AchievementModel({
    required this.achievementId,
    required this.name,
    required this.achievementTypeId,
  });

  factory AchievementModel.fromJson(Map<String, dynamic> json) => AchievementModel(
    achievementId: json["achievementId"] ?? 0,
    name: json["name"] ?? "",
    achievementTypeId: json["achievementTypeId"] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    "achievementId": achievementId,
    "name": name,
    "achievementTypeId": achievementTypeId,
  };
}
