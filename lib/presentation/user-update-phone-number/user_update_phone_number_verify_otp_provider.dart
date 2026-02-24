import 'dart:async';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum UserUpdatePhoneNumberVerifyOtpStatus {
  idle,
  loading,
  success,
  error,
  invalidOtp,
  resendSuccess,
  resendError,
}

class UserUpdatePhoneNumberVerifyOtpProvider extends ChangeNotifier {
  final UserService _userService = locator<UserService>();

  UserUpdatePhoneNumberVerifyOtpStatus _status = UserUpdatePhoneNumberVerifyOtpStatus.idle;
  UserUpdatePhoneNumberVerifyOtpStatus get status => _status;
  bool get isLoading => _status == UserUpdatePhoneNumberVerifyOtpStatus.loading;

  final List<TextEditingController> otpControllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> otpFocusNodes = List.generate(4, (_) => FocusNode());

  final ValueNotifier<int> resendCountdown = ValueNotifier<int>(0);
  Timer? _timer;

  bool _showErrors = false;
  bool get showErrors => _showErrors;

  String _newPhone = '';
  void setNewPhone(String phone) {
    _newPhone = phone;
  }

  @override
  void dispose() {
    for (var c in otpControllers) {
      c.dispose();
    }
    for (var f in otpFocusNodes) {
      f.dispose();
    }
    _timer?.cancel();
    resendCountdown.dispose();
    super.dispose();
  }

  void startResendCountdown() {
    resendCountdown.value = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendCountdown.value > 0) {
        resendCountdown.value--;
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> resendOtp() async {
    if (_newPhone.isEmpty) return;
    try {
      final response = await _userService.sendOtpToNewPhoneNumber(newPhone: _newPhone);
      if (response != null && response.success) {
        _status = UserUpdatePhoneNumberVerifyOtpStatus.resendSuccess;
        startResendCountdown();
      } else {
        _status = UserUpdatePhoneNumberVerifyOtpStatus.resendError;
      }
    } catch (_) {
      _status = UserUpdatePhoneNumberVerifyOtpStatus.resendError;
    } finally {
      notifyListeners();
      Future.delayed(const Duration(seconds: 1), () {
        _status = UserUpdatePhoneNumberVerifyOtpStatus.idle;
        notifyListeners();
      });
    }
  }

  Future<void> verifyAndUpdate() async {
    final otp = otpControllers.map((c) => c.text).join();
    if (otp.length < 4) {
      _showErrors = true;
      notifyListeners();
      return;
    }

    _status = UserUpdatePhoneNumberVerifyOtpStatus.loading;
    _showErrors = false;
    notifyListeners();

    try {
      final verifySuccess = await _userService.verifyOtpForNewPhoneNumber(
        newPhone: _newPhone,
        code: otp,
      );

      if (verifySuccess) {
        final updateSuccess = await _userService.updateUserPhoneNumber(_newPhone);
        if (updateSuccess) {
          _status = UserUpdatePhoneNumberVerifyOtpStatus.success;
        } else {
          _status = UserUpdatePhoneNumberVerifyOtpStatus.error;
        }
      } else {
        _status = UserUpdatePhoneNumberVerifyOtpStatus.invalidOtp;
      }
    } catch (_) {
      _status = UserUpdatePhoneNumberVerifyOtpStatus.error;
    } finally {
      notifyListeners();
    }
  }

  void resetState() {
    _status = UserUpdatePhoneNumberVerifyOtpStatus.idle;
    _showErrors = false;
    for (var controller in otpControllers) {
      controller.clear();
    }
    _timer?.cancel();
    resendCountdown.value = 0;
    notifyListeners();
  }

  void resetStatus() {
    _status = UserUpdatePhoneNumberVerifyOtpStatus.idle;
    notifyListeners();
  }
}
