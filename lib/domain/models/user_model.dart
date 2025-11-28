class UserModel {
  final int userId;
  final int userTypeId;
  final int userOnboardingState;

  UserModel({
    required this.userId,
    required this.userTypeId,
    required this.userOnboardingState
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'] ?? 0,
      userTypeId: json['userTypeId'] ?? 0,
      userOnboardingState: json['userOnboardingState'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userTypeId': userTypeId,
      'userOnboardingState': userOnboardingState,
    };
  }
}
