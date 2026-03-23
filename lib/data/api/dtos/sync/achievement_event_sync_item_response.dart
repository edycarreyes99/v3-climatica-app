class AchievementEventSyncItemResponse {
  final int achievementId;
  final int eventId;
  final int ruleTypeId;
  final int? targetCount;

  AchievementEventSyncItemResponse({
    required this.achievementId,
    required this.eventId,
    required this.ruleTypeId,
    this.targetCount,
  });

  factory AchievementEventSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      AchievementEventSyncItemResponse(
        achievementId: json['achievementId'] ?? 0,
        eventId: json['eventId'] ?? 0,
        ruleTypeId: json['ruleTypeId'] ?? 0,
        targetCount: json['targetCount'],
      );

  Map<String, dynamic> toJson() => {
        'achievementId': achievementId,
        'eventId': eventId,
        'ruleTypeId': ruleTypeId,
        'targetCount': targetCount,
      };
}
