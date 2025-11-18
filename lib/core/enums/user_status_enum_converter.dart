import 'package:floor/floor.dart';
import 'package:v3_climatica_app/core/enums/user_status_enum.dart';

class UserStatusEnumConverter extends TypeConverter<UserStatusEnum, int> {
  @override
  UserStatusEnum decode(int databaseValue) {
    return UserStatusEnum.fromValue(databaseValue);
  }

  @override
  int encode(UserStatusEnum value) => value.value;
}
