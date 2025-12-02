import 'dart:async';

import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/services/auth_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locale_provider.dart';
import 'package:v3_climatica_app/locator.dart';

/// Defines possible states for the OTP validation process.
enum CodeVerificationStatus {
  idle,
  loading,
  error,
  verifysuccess,
  verifyerror,
  resendError,
  resendSuccess,
}

class CodeVerificationProvider extends ChangeNotifier {
  CodeVerificationStatus _status = CodeVerificationStatus.idle;

  CodeVerificationStatus get status => _status;
  final resendCountdown = ValueNotifier<int>(0);
  Timer? _timer;

  final authService = locator<AuthService>();
  final userService = locator<UserService>();
  final localeProvider = locator<LocaleProvider>();
  String codeUserLanguage = "";

  bool get isLoading => _status == CodeVerificationStatus.loading;

  Future<void> verifyCode(String countryCode, phone, String codeOtp) async {
    _status = CodeVerificationStatus.loading;
    notifyListeners();

    try {
      final session = await authService.verifyOtp(
        countryCode: countryCode,
        phone: phone,
        code: codeOtp,
      );
      if (session) {
        final prefs = await AuthPreferences.getInstance();
        codeUserLanguage = prefs.getLocale()!;
        await prefs.saveSession(session.token);
        await prefs.setUserId(session.userId);
        await prefs.setCountryId(session.countryId);
        codeUserLanguage = session.languageCode;

        _status = CodeVerificationStatus.verifysuccess;
      } else {
        _status = CodeVerificationStatus.verifyerror;
      }
    } catch (_) {
      _status = CodeVerificationStatus.error;
    }

    notifyListeners();
  }

  Future<void> resendCode(String countryCode, String phone) async {
    try {
      final success = await authService.sendOtp(
        countryCode: countryCode,
        phone: phone,
      );

      if (success) {
        _status = CodeVerificationStatus.resendSuccess;
        startResendCountdown();
      } else {
        _status = CodeVerificationStatus.resendError;
      }
    } catch (e) {
      _status = CodeVerificationStatus.error;
    }

    notifyListeners();
  }

  void startResendCountdown({int initialSeconds = 300}) {
    if (resendCountdown.value > 0) return;
    resendCountdown.value = initialSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendCountdown.value > 0) {
        resendCountdown.value--;
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    resendCountdown.dispose();
    super.dispose();
  }

  void reset() {
    _status = CodeVerificationStatus.idle;
    notifyListeners();
  }
}
