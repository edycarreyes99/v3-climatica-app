import 'package:floor/floor.dart';

@Entity(tableName: "User")
class UserEntity {

  @primaryKey
  final int userId;

  final String countryCode;

  final String phoneNumber;

  final int userTypeId;

  final int userStateId;

  final bool status;

  final int userOnboardingState;

  UserEntity({
    required this.userId,
    required this.countryCode,
    required this.phoneNumber,
    required this.userTypeId,
    required this.userStateId,
    required this.status,
    required this.userOnboardingState,
  });
}
