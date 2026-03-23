class UserAchievementEventModel {
  final int eventId;
  final int quantity;
  final bool status;

  UserAchievementEventModel({
    required this.eventId,
    required this.quantity,
    required this.status,
  });

  factory UserAchievementEventModel.fromJson(Map<String, dynamic> json) =>
      UserAchievementEventModel(
        eventId: json["eventId"] ?? 0,
        quantity: json["quantity"] ?? "",
        status: json["status"] ?? false,
      );
}
  