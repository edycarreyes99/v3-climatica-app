import 'package:v3_climatica_app/data/api/dtos/user_type/user_types_response.dart';
import 'package:v3_climatica_app/data/api/services/user_type_service.dart';

class UserTypeController {
  final UserTypeService api;

  UserTypeController({required this.api});

  Future<UserTypesResponse> syncUserType() async {
    try {
      final result = await api.syncUserType();
      return result;
    } catch (e) {
      rethrow;
    }
  }
}
