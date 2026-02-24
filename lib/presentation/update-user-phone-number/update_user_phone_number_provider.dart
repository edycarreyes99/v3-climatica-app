import 'dart:async';
import 'package:v3_climatica_app/core/utils/network_util.dart';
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
  noConnectionError,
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
  CountryEntity? _selectedCountry;
  bool _isLoadingCountry = true;

  UserModel? get currentUser => _currentUser;
  CountryEntity? get selectedCountry => _selectedCountry;
  bool get isLoadingCountry => _isLoadingCountry;

  late TextFieldValidator currentPhoneValidator;
  late TextFieldValidator newPhoneValidator;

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
    super.dispose();
  }

  Future<void> init() async {
    _status = UpdateUserPhoneNumberStateEnum.loading;
    _isLoadingCountry = true;
    notifyListeners();

    try {
      _currentUser = await _userService.getUser();

      final savedCountryId = _authPreferences.getCountryId();
      if (savedCountryId != null) {
        _selectedCountry = await _countryService.countryRepository.getById(savedCountryId);
      }

      if (_selectedCountry == null) {
        // Fallback to all if somehow not saved or not found by ID (though it should be there)
        final all = await _countryService.countryRepository.getAll();
        if (all.isNotEmpty) {
          _selectedCountry = all.first;
        }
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

    final hasConnection = await NetworkUtil.hasConnection();
    if (!hasConnection) {
      _status = UpdateUserPhoneNumberStateEnum.noConnectionError;
      notifyListeners();
      return;
    }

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

  bool get isNewPhoneSameAsCurrent {
    if (_currentUser == null || _selectedCountry == null) return false;

    final entered =
        newPhoneValidator.controller.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (entered.isEmpty) return false;

    final prefix = _selectedCountry!.entryNumber.toString();
    final cleanCurrent =
        _currentUser!.phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final cleanNewWithPrefix = '$prefix$entered';

    return cleanCurrent == entered ||
        cleanCurrent == cleanNewWithPrefix ||
        (cleanCurrent.startsWith(prefix) &&
            cleanCurrent.length > prefix.length &&
            cleanCurrent.substring(prefix.length) == entered);
  }

  void resetStatus() {
    _status = UpdateUserPhoneNumberStateEnum.idle;
    notifyListeners();
  }

  void resetState() {
    _flowState = UpdateUserPhoneNumberFlowEnum.input;
    _status = UpdateUserPhoneNumberStateEnum.idle;
    newPhoneValidator.controller.clear();
    notifyListeners();
  }
}
