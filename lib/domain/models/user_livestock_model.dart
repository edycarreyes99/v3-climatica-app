class UserLivestockModel {
  final int userId;
  final int livestockId;
  final bool status;

  UserLivestockModel({
    required this.userId,
    required this.livestockId,
    required this.status,
  });

  factory UserLivestockModel.fromJson(Map<String, dynamic> json) {
    return UserLivestockModel(
      userId: json["userId"] ?? 0,
      livestockId: json["livestockId"] ?? 0,
      status: json["status"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "userId": userId,
      "livestockId": livestockId,
      "status": status,
    };
  }
}
