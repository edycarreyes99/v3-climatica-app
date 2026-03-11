class RegisterEventResponse {
  final bool success;
  final RegisterEventDataResponse? data;
  final int? errorCode;

  RegisterEventResponse({
    required this.success,
    required this.data,
    this.errorCode,
  });

  factory RegisterEventResponse.fromJson(Map<String, dynamic> json) =>
      RegisterEventResponse(
        success: json['success'],
        data: json['data'] != null
            ? RegisterEventDataResponse.fromJson(json['data'])
            : null,
        errorCode: json['errorCode'],
      );
}

class RegisterEventDataResponse {
  final List<UserAchievementItemResponse> userAchievements;
  final List<UserAchievementEventItemResponse> userAchievementEvents;

  RegisterEventDataResponse({
    required this.userAchievements,
    required this.userAchievementEvents,
  });

  factory RegisterEventDataResponse.fromJson(Map<String, dynamic> json) =>
      RegisterEventDataResponse(
        userAchievements: (json['userAchievements'] as List)
            .map((e) => UserAchievementItemResponse.fromJson(e))
            .toList(),
        userAchievementEvents: (json['userAchievementEvents'] as List)
            .map((e) => UserAchievementEventItemResponse.fromJson(e))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
    'userAchievements': userAchievements.map((e) => e.toJson()).toList(),
    'userAchievementEvents': userAchievementEvents
        .map((e) => e.toJson())
        .toList(),
  };
}

class UserAchievementItemResponse {
  final int achievementId;
  final DateTime earnedAt;

  UserAchievementItemResponse({
    required this.achievementId,
    required this.earnedAt,
  });

  factory UserAchievementItemResponse.fromJson(Map<String, dynamic> json) =>
      UserAchievementItemResponse(
        achievementId: json['achievementId'] ?? 0,
        earnedAt: json['earnedAt'] != null
            ? DateTime.parse(json['earnedAt'])
            : DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
    'achievementId': achievementId,
    'earnedAt': earnedAt.toIso8601String(),
  };
}

class UserAchievementEventItemResponse {
  final int achievementId;
  final int eventId;
  final int quantity;
  final bool status;

  UserAchievementEventItemResponse({
    required this.achievementId,
    required this.eventId,
    required this.quantity,
    required this.status,
  });

  factory UserAchievementEventItemResponse.fromJson(
    Map<String, dynamic> json,
  ) => UserAchievementEventItemResponse(
    achievementId: json['achievementId'] ?? 0,
    eventId: json['eventId'] ?? 0,
    quantity: json['quantity'] ?? 0,
    status: json['status'] ?? false,
  );

  Map<String, dynamic> toJson() => {
    'achievementId': achievementId,
    'eventId': eventId,
    'quantity': quantity,
    'status': status,
  };
}
