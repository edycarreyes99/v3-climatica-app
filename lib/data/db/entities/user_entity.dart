import 'package:floor/floor.dart';

@Entity(tableName: "User")
class UserEntity {
  @primaryKey
  final int userId;

  final String countryCode;

  final String phoneNumber;

  final int userTypeId;

  final int userStateId;

  final int userOnboardingState;

  final int languageId;

  final bool status;

  final bool modified;

  UserEntity({
    required this.userId,
    required this.countryCode,
    required this.phoneNumber,
    required this.userTypeId,
    required this.userStateId,
    required this.userOnboardingState,
    required this.languageId,
    required this.status,
    required this.modified
  });
}
