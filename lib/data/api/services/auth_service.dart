
class AuthService {

  static Future<bool> sendOtp(String countryCode, String phone) async {
    await Future.delayed(const Duration(seconds: 2));
    return true; // simulate success
  }

  static Future<String?> verifyOtp(String countryCode, String phone, String otp) async {
    await Future.delayed(const Duration(seconds: 1));
    if (otp == '444444') return 'FAKE_TOKEN_444444'; // simulate valid token
    return null;
  }
}
