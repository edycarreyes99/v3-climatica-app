import 'package:v3_climatica_app/data/api/services/auth_service.dart';

class AuthRepository {
  final AuthService _api;

  AuthRepository(this._api);

  Future<bool> sendOtp({
    required String countryCode,
    required String phone,
  }) async {
    try {
      final success = await _api.sendOtp(countryCode, phone);
      return success;
    } catch (e) {
      rethrow;
    }
  }

}
