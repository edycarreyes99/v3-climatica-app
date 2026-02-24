import 'dart:async';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum UpdateUserPhoneNumberVerifyOtpStatus {
  idle,
  loading,
  success,
  error,
  invalidOtp,
  resendSuccess,
  resendError,
}

class UpdateUserPhoneNumberVerifyOtpProvider extends ChangeNotifier {
  final UserService _userService = locator<UserService>();

  UpdateUserPhoneNumberVerifyOtpStatus _status = UpdateUserPhoneNumberVerifyOtpStatus.idle;
  UpdateUserPhoneNumberVerifyOtpStatus get status => _status;
  bool get isLoading => _status == UpdateUserPhoneNumberVerifyOtpStatus.loading;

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
    for (var c in otpControllers) c.dispose();
    for (var f in otpFocusNodes) f.dispose();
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
        _status = UpdateUserPhoneNumberVerifyOtpStatus.resendSuccess;
        startResendCountdown();
      } else {
        _status = UpdateUserPhoneNumberVerifyOtpStatus.resendError;
      }
    } catch (_) {
      _status = UpdateUserPhoneNumberVerifyOtpStatus.resendError;
    } finally {
      notifyListeners();
      Future.delayed(const Duration(seconds: 1), () {
        _status = UpdateUserPhoneNumberVerifyOtpStatus.idle;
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

    _status = UpdateUserPhoneNumberVerifyOtpStatus.loading;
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
          _status = UpdateUserPhoneNumberVerifyOtpStatus.success;
        } else {
          _status = UpdateUserPhoneNumberVerifyOtpStatus.error;
        }
      } else {
        _status = UpdateUserPhoneNumberVerifyOtpStatus.invalidOtp;
      }
    } catch (_) {
      _status = UpdateUserPhoneNumberVerifyOtpStatus.error;
    } finally {
      notifyListeners();
    }
  }

  void resetState() {
    _status = UpdateUserPhoneNumberVerifyOtpStatus.idle;
    _showErrors = false;
    for (var controller in otpControllers) {
      controller.clear();
    }
    _timer?.cancel();
    resendCountdown.value = 0;
    notifyListeners();
  }

  void resetStatus() {
    _status = UpdateUserPhoneNumberVerifyOtpStatus.idle;
    notifyListeners();
  }
}
