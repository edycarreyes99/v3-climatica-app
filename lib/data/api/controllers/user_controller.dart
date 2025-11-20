import 'package:v3_climatica_app/data/api/dtos/user/update_my_user_type_response.dart';
import 'package:v3_climatica_app/data/api/services/user_service.dart';

class UserController {
  final UserService api;

  UserController({required this.api});

  Future<UpdateMyUserTypeResponse> updateMyUserType({
    required int userTypeId,
  }) async {
    try {
      final result = await api.updateMyUserType(userTypeId);
      return result;
    } catch (e) {
      rethrow;
    }
  }

}
