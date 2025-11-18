import 'package:floor/floor.dart';
import 'package:v3_climatica_app/core/enums/user_status_enum.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';

@Entity(tableName: "User")
class UserEntity {
  @PrimaryKey(autoGenerate: true)
  final int? userId;

  final String? countryCode;

  final String? phoneNumber;

  final UserTypeEnum? userType;

  final UserStatusEnum? userStateId;

  final bool status;

  UserEntity({
    required this.userId,
    required this.countryCode,
    required this.phoneNumber,
    required this.userType,
    required this.userStateId,
    required this.status,
  });
}
