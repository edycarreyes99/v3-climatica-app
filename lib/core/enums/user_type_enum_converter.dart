import 'package:floor/floor.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';

class UserTypeEnumConverter extends TypeConverter<UserTypeEnum, int> {
  @override
  UserTypeEnum decode(int databaseValue) {
    return UserTypeEnum.fromValue(databaseValue);
  }

  @override
  int encode(UserTypeEnum value) => value.value;
}
