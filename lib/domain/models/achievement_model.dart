class AchievementModel {
  final int achievementId;
  final String name;
  final String description;
  final String imagenUrl;
  final String iconUrl;
  final bool firstAchievement;
  final int achievementTypeId;

  AchievementModel({
    required this.achievementId,
    required this.name,
    required this.description,
    required this.imagenUrl,
    required this.iconUrl,
    required this.firstAchievement,
    required this.achievementTypeId,
  });

  factory AchievementModel.fromJson(Map<String, dynamic> json) => AchievementModel(
    achievementId: json["achievementId"] ?? 0,
    name: json["name"] ?? "",
    description: json["description"] ?? "",
    iconUrl: json["iconUrl"] ?? "",
    imagenUrl: json["imagenUrl"] ?? "",
    firstAchievement: json["firstAchievement"] ?? false,
    achievementTypeId: json["achievementTypeId"] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    "achievementId": achievementId,
    "name": name,
    "description": description,
    "imagenUrl": imagenUrl,
    "iconUrl": iconUrl,
    "firstAchievement": firstAchievement,
    "achievementTypeId": achievementTypeId,
  };
}
