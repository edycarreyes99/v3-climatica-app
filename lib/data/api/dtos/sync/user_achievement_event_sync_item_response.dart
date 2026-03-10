class UserAchievementEventSyncItemResponse {
  final int userId;
  final int achievementId;
  final int eventId;
  final int quantity;
  final bool status;

  UserAchievementEventSyncItemResponse({
    required this.userId,
    required this.achievementId,
    required this.eventId,
    required this.quantity,
    required this.status,
  });

  factory UserAchievementEventSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      UserAchievementEventSyncItemResponse(
        userId: json['userId'] ?? 0,
        achievementId: json['achievementId'] ?? 0,
        eventId: json['eventId'] ?? 0,
        quantity: json['quantity'] ?? 0,
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'achievementId': achievementId,
    'eventId': eventId,
    'quantity': quantity,
    'status': status,
  };
}
