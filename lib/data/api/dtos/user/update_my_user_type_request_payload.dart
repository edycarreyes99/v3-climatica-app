import 'package:v3_climatica_app/core/enums/user_type_enum.dart';

class UpdateMyUserTypeRequestPayload {
  final UserTypeEnum userType;

  UpdateMyUserTypeRequestPayload({required this.userType});

  Map<String, dynamic> toJson() => {"userType": userType.value};

  static UserTypeEnum fromJson(Map<String, dynamic> json) {
    final value = json["userType"];
    if (value is int) {
      return UserTypeEnum.fromValue(value);
    }

    return UserTypeEnum.unassigned;
  }
}
