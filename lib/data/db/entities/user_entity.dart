import 'package:floor/floor.dart';

@Entity(tableName: "User")
class UserEntity {
  @primaryKey
  final int userId;
  
  final String name;

  final String countryCode;

  final String phoneNumber;

  final int userTypeId;

  final int userStateId;

  final int userOnboardingState;

  final int languageId;

  final String languageCode;

  final bool status;

  UserEntity({
    required this.userId,
    required this.name,
    required this.countryCode,
    required this.phoneNumber,
    required this.userTypeId,
    required this.userStateId,
    required this.userOnboardingState,
    required this.languageId,
    required this.languageCode,
    required this.status,
  });
}
