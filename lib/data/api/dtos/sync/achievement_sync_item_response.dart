class AchievementSyncItemResponse {
  final int achievementId;
  final String name;
  final String description;
  final String iconUrl;
  final bool firstAchievement;
  final int achievementTypeId;

  AchievementSyncItemResponse({
    required this.achievementId,
    required this.name,
    required this.description,
    required this.iconUrl,
    required this.firstAchievement,
    required this.achievementTypeId,
  });

  factory AchievementSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      AchievementSyncItemResponse(
        achievementId: json['achievementId'] ?? 0,
        name: json['name'] ?? '',
        description: json['description'] ?? '',
        iconUrl: json['iconUrl'] ?? '',
        firstAchievement: json['firstAchievement'] ?? false,
        achievementTypeId: json['achievementTypeId'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
    'achievementId': achievementId,
    'name': name,
    "description": description,
    "iconUrl": iconUrl,
    "firstAchievement": firstAchievement,
    'achievementTypeId': achievementTypeId,
  };
}
