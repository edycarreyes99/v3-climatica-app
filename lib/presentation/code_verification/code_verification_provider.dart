import 'package:flutter/material.dart';
import 'package:v3_climatica_app/shared_preferences.dart';

/// Defines possible states for the OTP validation process.
enum CodeVerificationStatus {
  idle,
  loading,
  success,
  error,
}

class CodeVerificationProvider extends ChangeNotifier {
  CodeVerificationStatus _status = CodeVerificationStatus.idle;
  CodeVerificationStatus get status => _status;

  bool get isLoading => _status == CodeVerificationStatus.loading;

  /// Simulates OTP validation and saves session token.
  Future<void> verifyCode(String code) async {
    _status = CodeVerificationStatus.loading;
    notifyListeners();

    try {
      // Simulate backend delay
      await Future.delayed(const Duration(seconds: 1));

      if (code == "4444" ) {
        final prefs = await AuthPreferences.getInstance();
        await prefs.saveSession("FAKE_TOKEN4444");

        _status = CodeVerificationStatus.success;
      } else {
        _status = CodeVerificationStatus.error;
      }
    } catch (_) {
      _status = CodeVerificationStatus.error;
    }

    notifyListeners();
  }

  void reset() {
    _status = CodeVerificationStatus.idle;
    notifyListeners();
  }
}
