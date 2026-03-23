import 'package:v3_climatica_app/domain/models/service_model.dart';

class SessionModel {
  final String token;
  final int userId;
  final String firstName;
  final String lastName;
  final int userTypeId;
  final String userName;
  final int languageId;
  final String languageCode;
  final int userOnboardingState;
  final int countryId;
  final List<CountryServiceModel> countryServices;
  final String isoAlpha2Code;

  final String? gender;
  final String? birthDate;
  final int? departmentId;
  final String? email;
  final String? dpi;
  final String? profileImageUrl;
  final int resilienceLevelId;
  final int resilienceScore;

  SessionModel({
    required this.token,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.userName,
    required this.userTypeId,
    required this.languageId,
    required this.languageCode,
    required this.userOnboardingState,
    required this.countryId,
    required this.countryServices,
    required this.isoAlpha2Code,
    this.gender,
    this.birthDate,
    this.departmentId,
    this.email,
    this.dpi,
    this.profileImageUrl,
    this.resilienceLevelId = 1,
    this.resilienceScore = 0,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      token: json['token'] ?? '',
      userId: json['userId'] ?? 0,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      userName: json['userName'] ?? '',
      userTypeId: json['userTypeId'] ?? 0,
      languageId: json['languageId'] ?? 0,
      languageCode: json['languageCode'] ?? '',
      userOnboardingState: json['userOnboardingState'] ?? 0,
      countryId: json['countryId'] ?? 0,
      countryServices: (json['countryServices'] as List)
          .map((e) => CountryServiceModel.fromJson(e))
          .toList(),
      gender: json['gender'],
      birthDate: json['birthDate'],
      departmentId: json['departmentId'],
      email: json['email'],
      dpi: json['dpi'],
      profileImageUrl: json['profileImageUrl'],
      isoAlpha2Code: json['isoAlpha2Code'] ?? '',
      resilienceLevelId: json['resilienceLevelId'] ?? 1,
      resilienceScore: json['resilienceScore'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'userId': userId,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': userName,
      'userTypeId': userTypeId,
      'languageId': languageId,
      'languageCode': languageCode,
      'userOnboardingState': userOnboardingState,
      'countryId': countryId,
      'countryServices': countryServices,
      'gender': gender,
      'birthDate': birthDate,
      'departmentId': departmentId,
      'email': email,
      'dpi': dpi,
      'profileImageUrl': profileImageUrl,
      'isoAlpha2Code': isoAlpha2Code,
      'resilienceLevelId': resilienceLevelId,
      'resilienceScore': resilienceScore,
    };
  }
}
