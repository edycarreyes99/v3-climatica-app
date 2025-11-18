import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/data/api/dtos/user/update_my_user_type_response.dart';
import 'package:v3_climatica_app/data/api/services/user_service.dart';

class UserController {
  final UserService userService;

  UserController({required this.userService});

  Future<UpdateMyUserTypeResponse> updateMyUserType({
    required UserTypeEnum userType,
  }) async {
    try {
      final result = await userService.updateMyUserType(userType);
      return result;
    } catch (error) {
      rethrow;
    }
  }
}
