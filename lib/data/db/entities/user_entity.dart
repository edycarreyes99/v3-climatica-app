import 'package:floor/floor.dart';

@Entity(tableName: "User")
class UserEntity {
  @primaryKey
  final int userId;

  final String firstName;
  final String lastName;
  final String phoneNumber;
  final int userTypeId;
  final int userStateId;
  final int userOnboardingState;
  final int languageId;
  final String languageCode;
  final bool status;

  final String? gender;
  final String? birthDate;
  final int? departmentId;
  final String? email;
  final String? dpi;
  final String? profileImageUrl;
  final int resilienceLevelId;
  final int resilienceScore;
  final bool needsSync;

  UserEntity({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.userTypeId,
    required this.userStateId,
    required this.userOnboardingState,
    required this.languageId,
    required this.languageCode,
    required this.status,
    this.gender,
    this.birthDate,
    this.departmentId,
    this.email,
    this.dpi,
    this.profileImageUrl,
    this.resilienceLevelId = 1,
    this.resilienceScore = 0,
    this.needsSync = false,
  });
}