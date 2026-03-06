class AchievementSyncItemResponse {
  final int achievementId;
  final String name;
  final int achievementTypeId;
  final bool status;

  AchievementSyncItemResponse({
    required this.achievementId,
    required this.name,
    required this.achievementTypeId,
    required this.status,
  });

  factory AchievementSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      AchievementSyncItemResponse(
        achievementId: json['achievementId'] ?? 0,
        name: json['name'] ?? '',
        achievementTypeId: json['achievementTypeId'] ?? 0,
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'achievementId': achievementId,
    'name': name,
    'achievementTypeId': achievementTypeId,
    'status': status,
  };
}
