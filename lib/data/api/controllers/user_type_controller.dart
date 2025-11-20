import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/data/api/dtos/user_type/update_my_user_type_response.dart';
import 'package:v3_climatica_app/data/api/dtos/user_type/user_types_response.dart';
import 'package:v3_climatica_app/data/api/services/user_type_service.dart';

class UserTypeController {
  final UserTypeService _userService;

  UserTypeController({required UserTypeService userService})
    : _userService = userService;

  Future<UpdateMyUserTypeResponse> updateMyUserType({
    required UserTypeEnum userType,
  }) async {
    try {
      final result = await _userService.updateMyUserType(userType);
      return result;
    } catch (error) {
      rethrow;
    }
  }

  Future<UserTypesResponse> syncUserTypes() async {
    try {
      final result = await _userService.syncUserTypes();
      return result;
    } catch (error) {
      rethrow;
    }
  }
}
