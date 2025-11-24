import 'package:v3_climatica_app/data/api/dtos/user/update_my_user_type_response.dart';
import 'package:v3_climatica_app/data/api/dtos/user/update_user_interest_response.dart';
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

  Future<UpdateUserInterestResponse> updateUserInterest({
    required List<int> cropIds,
    required List<int> livestockIds,
    required List<int> pastureIds,
  }) async {
    try {
      final result = await api.updateUserInterest(cropIds, livestockIds, pastureIds);
      return result;
    } catch (e) {
      rethrow;
    }
  }
}
