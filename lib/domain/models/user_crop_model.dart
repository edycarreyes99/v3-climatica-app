class UserCropModel {
  final int userId;
  final int cropId;
  final bool status;

  UserCropModel({
    required this.userId,
    required this.cropId,
    required this.status,
  });

  factory UserCropModel.fromJson(Map<String, dynamic> json) {
    return UserCropModel(
      userId: json["userId"] ?? 0,
      cropId: json["cropId"] ?? 0,
      status: json["status"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "userId": userId,
      "cropId": cropId,
      "status": status,
    };
  }
}
