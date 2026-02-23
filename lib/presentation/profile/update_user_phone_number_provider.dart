import 'dart:async';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/user_error_code_enum.dart';
import 'package:v3_climatica_app/core/validators/text_field_validator.dart';
import 'package:v3_climatica_app/data/db/entities/country_entity.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/domain/services/country_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum UpdateUserPhoneNumberFlowEnum { input, otp }

enum UpdateUserPhoneNumberStateEnum {
  idle,
  loading,
  success,
  error,
  invalidOtp,
  alreadyExistsError,
  resendSuccess,
  resendError,
  validateError,
  samePhoneError,
  otpSent,
}

class UpdateUserPhoneNumberProvider extends ChangeNotifier {
  final UserService _userService = locator<UserService>();
  final CountryService _countryService = locator<CountryService>();
  final AuthPreferences _authPreferences = locator<AuthPreferences>();

  final formKey = GlobalKey<FormState>();

  UpdateUserPhoneNumberFlowEnum _flowState = UpdateUserPhoneNumberFlowEnum.input;
  UpdateUserPhoneNumberStateEnum _status = UpdateUserPhoneNumberStateEnum.idle;

  UpdateUserPhoneNumberFlowEnum get flowState => _flowState;
  UpdateUserPhoneNumberStateEnum get status => _status;

  UserModel? _currentUser;
  List<CountryEntity> _countries = [];
  CountryEntity? _selectedCountry;
  bool _isLoadingCountry = true;

  UserModel? get currentUser => _currentUser;
  List<CountryEntity> get countries => _countries;
  CountryEntity? get selectedCountry => _selectedCountry;
  bool get isLoadingCountry => _isLoadingCountry;

  late TextFieldValidator currentPhoneValidator;
  late TextFieldValidator newPhoneValidator;

  final List<TextEditingController> otpControllers =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> otpFocusNodes = List.generate(4, (_) => FocusNode());

  final ValueNotifier<int> resendCountdown = ValueNotifier<int>(0);
  Timer? _timer;

  UpdateUserPhoneNumberProvider() {
    currentPhoneValidator = TextFieldValidator(
      emptyMessage: '',
      required: false,
    );

    newPhoneValidator = TextFieldValidator(
      emptyMessage: '',
      required: true,
      minLength: 8,
      maxLength: 8,
      pattern: RegExp(r'^[0-9]+$'),
    );
  }

  @override
  void dispose() {
    currentPhoneValidator.dispose();
    newPhoneValidator.dispose();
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

  Future<void> init() async {
    _status = UpdateUserPhoneNumberStateEnum.loading;
    _isLoadingCountry = true;
    notifyListeners();

    try {
      _countries = await _countryService.countryRepository.getAll();
      _currentUser = await _userService.getUser();

      final savedCountryId = _authPreferences.getCountryId();
      if (savedCountryId != null) {
        _selectedCountry = _countries.firstWhere(
          (c) => c.countryId == savedCountryId,
          orElse: () => _countries.first,
        );
      } else {
        _selectedCountry = _countries.isNotEmpty ? _countries.first : null;
      }

      _updateValidatorsRules();

      if (_currentUser != null) {
        currentPhoneValidator.controller.text = _currentUser!.phoneNumber;
      }

      _status = UpdateUserPhoneNumberStateEnum.idle;
    } catch (_) {
      _status = UpdateUserPhoneNumberStateEnum.error;
    } finally {
      _isLoadingCountry = false;
      notifyListeners();
    }
  }

  void _updateValidatorsRules() {
    if (_selectedCountry == null) return;
    newPhoneValidator.updateRules(
      newMinLength: _selectedCountry!.phoneDigits,
      newMaxLength: _selectedCountry!.phoneDigits,
    );
  }

  set selectedCountry(CountryEntity? country) {
    _selectedCountry = country;
    _updateValidatorsRules();
    notifyListeners();
  }

  int maxDigitsForCountry(CountryEntity? country) {
    return country?.phoneDigits ?? 8;
  }

  void configureValidators({
    required String requiredMessage,
    required String minLengthMessage,
    required String maxLengthMessage,
    required String invalidMessage,
  }) {
    final currentValText = currentPhoneValidator.controller.text;
    final newValText = newPhoneValidator.controller.text;

    currentPhoneValidator.dispose();
    newPhoneValidator.dispose();

    currentPhoneValidator = TextFieldValidator(
      emptyMessage: '',
      required: false,
    )..controller.text = currentValText;

    newPhoneValidator = TextFieldValidator(
      emptyMessage: requiredMessage,
      shortMessage: minLengthMessage,
      longMessage: maxLengthMessage,
      invalidMessage: invalidMessage,
      required: true,
      minLength: _selectedCountry?.phoneDigits ?? 8,
      maxLength: _selectedCountry?.phoneDigits ?? 8,
      pattern: RegExp(r'^[0-9]+$'),
    )..controller.text = newValText;

    notifyListeners();
  }

  bool validateForm() {
    bool isFormValid = formKey.currentState?.validate() ?? false;

    newPhoneValidator.validateField();

    if (!newPhoneValidator.isValid) {
      isFormValid = false;
    }

    if (_selectedCountry == null) {
      isFormValid = false;
    }

    if (!isFormValid) {
      _status = UpdateUserPhoneNumberStateEnum.validateError;
      notifyListeners();
    }

    return isFormValid;
  }

  Future<void> sendVerificationOtp() async {
    if (!validateForm()) return;

    if (isNewPhoneSameAsCurrent) {
      _status = UpdateUserPhoneNumberStateEnum.samePhoneError;
      notifyListeners();
      return;
    }

    _status = UpdateUserPhoneNumberStateEnum.loading;
    notifyListeners();

    try {
      final response = await _userService.sendOtpToNewPhoneNumber(
        newPhone: newPhoneValidator.controller.text.trim(),
      );

      if (response != null && response.success) {
        _status = UpdateUserPhoneNumberStateEnum.otpSent;
        startResendCountdown();
      } else if (response != null && response.errorCode == UserErrorCodeEnum.userAlreadyExists.value) {
        _status = UpdateUserPhoneNumberStateEnum.alreadyExistsError;
      } else {
        _status = UpdateUserPhoneNumberStateEnum.error;
      }
    } catch (_) {
      _status = UpdateUserPhoneNumberStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> resendOtp() async {
    if (_selectedCountry == null) return;

    try {
      final response = await _userService.sendOtpToNewPhoneNumber(
        newPhone: newPhoneValidator.controller.text.trim(),
      );

      if (response != null && response.success) {
        _status = UpdateUserPhoneNumberStateEnum.resendSuccess;
        startResendCountdown();
      } else if (response != null && response.errorCode == UserErrorCodeEnum.userAlreadyExists.value) {
        _status = UpdateUserPhoneNumberStateEnum.alreadyExistsError;
      } else {
        _status = UpdateUserPhoneNumberStateEnum.resendError;
      }
    } catch (_) {
      _status = UpdateUserPhoneNumberStateEnum.resendError;
    } finally {
      notifyListeners();
      Future.delayed(const Duration(seconds: 1), () {
        _status = UpdateUserPhoneNumberStateEnum.idle;
        notifyListeners();
      });
    }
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

  Future<void> executePhoneUpdate() async {
    final otp = otpControllers.map((c) => c.text).join();
    if (otp.length < 4) return;

    _status = UpdateUserPhoneNumberStateEnum.loading;
    notifyListeners();

    try {
      final verifySuccess = await _userService.verifyOtpForNewPhoneNumber(
        newPhone: newPhoneValidator.controller.text.trim(),
        code: otp,
      );

      if (verifySuccess) {
        final updateSuccess = await _userService.updateUserPhoneNumber(
          newPhoneValidator.controller.text.trim(),
        );

        if (updateSuccess) {
          _status = UpdateUserPhoneNumberStateEnum.success;
        } else {
          _status = UpdateUserPhoneNumberStateEnum.error;
        }
      } else {
        _status = UpdateUserPhoneNumberStateEnum.invalidOtp;
      }
    } catch (_) {
      _status = UpdateUserPhoneNumberStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  bool get isNewPhoneSameAsCurrent {
    if (_currentUser == null) return false;
    final cleanCurrent = _currentUser!.phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final cleanNew = newPhoneValidator.controller.text.replaceAll(RegExp(r'[^0-9]'), '');
    return cleanCurrent == cleanNew;
  }

  void resetStatus() {
    _status = UpdateUserPhoneNumberStateEnum.idle;
    notifyListeners();
  }

  void switchToOtpFlow() {
    _flowState = UpdateUserPhoneNumberFlowEnum.otp;
    _status = UpdateUserPhoneNumberStateEnum.idle;
    notifyListeners();
  }

  void revertToInput() {
    _flowState = UpdateUserPhoneNumberFlowEnum.input;
    _status = UpdateUserPhoneNumberStateEnum.idle;
    for (var c in otpControllers) {
      c.clear();
    }
    _timer?.cancel();
    resendCountdown.value = 0;
    notifyListeners();
  }

  void resetState() {
    _flowState = UpdateUserPhoneNumberFlowEnum.input;
    _status = UpdateUserPhoneNumberStateEnum.idle;
    newPhoneValidator.controller.clear();
    for (var c in otpControllers) {
      c.clear();
    }
    _timer?.cancel();
    resendCountdown.value = 0;
    notifyListeners();
  }
}
