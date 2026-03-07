class UserModel {
  final int userId;
  final String firstName;
  final String lastName;
  final int userTypeId;
  final int userOnboardingState;
  final String phoneNumber;

  final String? gender;
  final String? birthDate;
  final int? departmentId;
  final String? email;
  final String? dpi;
  final String? profileImageUrl;
  final int resilienceLevelId;
  final int resilienceScore;

  UserModel({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.userTypeId,
    required this.userOnboardingState,
    required this.phoneNumber,
    this.gender,
    this.birthDate,
    this.departmentId,
    this.email,
    this.dpi,
    this.profileImageUrl,
    this.resilienceLevelId = 1,
    this.resilienceScore = 0,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'] ?? 0,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      userTypeId: json['userTypeId'] ?? 0,
      userOnboardingState: json['userOnboardingState'] ?? 0,
      phoneNumber: json['phoneNumber'] ?? '',
      gender: json['gender'],
      birthDate: json['birthDate'],
      departmentId: json['departmentId'],
      email: json['email'],
      dpi: json['dpi'],
      profileImageUrl: json['profileImageUrl'],
      resilienceLevelId: json['resilienceLevelId'] ?? 1,
      resilienceScore: json['resilienceScore'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'firstName': firstName,
      'lastName': lastName,
      'userTypeId': userTypeId,
      'userOnboardingState': userOnboardingState,
      'phoneNumber': phoneNumber,
      'gender': gender,
      'birthDate': birthDate,
      'departmentId': departmentId,
      'email': email,
      'dpi': dpi,
      'profileImageUrl': profileImageUrl,
      'resilienceLevelId': resilienceLevelId,
      'resilienceScore': resilienceScore,
    };
  }
}
