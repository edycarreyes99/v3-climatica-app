class UserPastureModel {
  final int userId;
  final int pastureId;
  final bool status;

  UserPastureModel({
    required this.userId,
    required this.pastureId,
    required this.status,
  });

  factory UserPastureModel.fromJson(Map<String, dynamic> json) {
    return UserPastureModel(
      userId: json["userId"] ?? 0,
      pastureId: json["pastureId"] ?? 0,
      status: json["status"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "userId": userId,
      "pastureId": pastureId,
      "status": status,
    };
  }
}
