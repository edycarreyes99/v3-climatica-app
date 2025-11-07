import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/api/controllers/auth_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/send_otp_response.dart';

class AuthProvider extends ChangeNotifier {
  final AuthController controller;

  AuthProvider({required this.controller});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<bool> sendOtp(countryCode, phone) async {
    _isLoading = true;
    notifyListeners();

    try {
      final SendOtpResponse response = await controller.sendOtp(
        countryCode: countryCode,
        phone: phone,
      );
      return response.success;
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    notifyListeners();
  }
}
