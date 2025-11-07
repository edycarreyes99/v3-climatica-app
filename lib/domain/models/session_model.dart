class SessionModel {
  final String token;
  final int userId;
  final String phoneNumber;

  SessionModel({
    required this.token,
    required this.userId,
    required this.phoneNumber,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      token: json['token'] ?? '',
      userId: json['userId'] ?? 0,
      phoneNumber: json['phoneNumber'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'userId': userId,
      'phoneNumber': phoneNumber,
    };
  }
}
