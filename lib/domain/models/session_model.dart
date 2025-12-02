import 'package:v3_climatica_app/domain/models/service_model.dart';

class SessionModel {
  final String token;
  final int userId;
  final String name;
  final int userTypeId;
  final String phoneNumber;
  final int languageId;
  final String languageCode;
  final int userOnboardingState;
  final int countryId;
  final List<CountryServiceModel> countryServices;

  SessionModel({
    required this.token,
    required this.userId,
    required this.name,
    required this.phoneNumber,
    required this.userTypeId,
    required this.languageId,
    required this.languageCode,
    required this.userOnboardingState,
    required this.countryId
    required this.userOnboardingState,
    required this.countryServices,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      token: json['token'] ?? '',
      userId: json['userId'] ?? 0,
      name: json['name'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      userTypeId: json['userTypeId'] ?? 0,
      languageId: json['languageId'] ?? 0,
      languageCode: json['languageCode'] ?? '',
      userOnboardingState: json['userOnboardingState'] ?? 0,
      countryId: json['countryId'] ?? 0
      countryServices: (json['countryServices'] as List)
          .map((e) => CountryServiceModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'userId': userId,
      'name': name,
      'phoneNumber': phoneNumber,
      'userTypeId': userTypeId,
      'languageId': languageId,
      'languageCode': languageCode,
      'userOnboardingState': userOnboardingState,
      'countryId': countryId
      'countryServices': countryServices
    };
  }
}
