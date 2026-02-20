import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/validators/text_field_validator.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/country_model.dart';
import 'package:v3_climatica_app/domain/services/auth_service.dart';
import 'package:v3_climatica_app/domain/services/country_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum PhoneRegistrationStatus {
  idle,
  invalidForm,
  loadingCountry,
  loadedCountry,
  loading,
  success,
  errorValidation,
  errorRequest,
  errorUnexpected,
}

class PhoneRegistrationProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();

  late TextFieldValidator phoneValidator;
  List<CountryModel> countries = [];
  CountryModel? selectedCountry;

  PhoneRegistrationStatus _status = PhoneRegistrationStatus.idle;
  PhoneRegistrationStatus get status => _status;

  bool get isLoading => _status == PhoneRegistrationStatus.loading;

  final countryService = locator<CountryService>();
  final authService = locator<AuthService>();

  void configureMessages({
    required String phoneEmptyMessage,
    required String phoneMinLengthMessage,
    required String phoneMaxLengthMessage,
    required String phoneInvalidMessage,
  }) {
    phoneValidator = TextFieldValidator(
      required: true,
      emptyMessage: phoneEmptyMessage,
      shortMessage: phoneMinLengthMessage,
      longMessage: phoneMaxLengthMessage,
      invalidMessage: phoneInvalidMessage,
      pattern: RegExp(r'^[0-9]+$'),
      minLength: 8,
      maxLength: 8,
    );
  }

  Future<void> loadInitialData() async {
    _status = PhoneRegistrationStatus.loadingCountry;
    countries = [];
    selectedCountry = null;
    notifyListeners();

    try {
      countries = await countryService.loadCountry();
      _status = PhoneRegistrationStatus.loadedCountry;
    } catch (_) {
      _status = PhoneRegistrationStatus.errorUnexpected;
    }

    notifyListeners();
  }

  void changeCountry(CountryModel? value) async {
    selectedCountry = value;
    phoneValidator.controller.clear();

    if (value != null) {
      final authPrefs = await AuthPreferences.getInstance();
      authPrefs.setCountryId(value.countryId);
    }

    maxDigitsForCountry(selectedCountry);
    phoneValidator.updateRules(
      newMinLength: value?.phoneDigits,
      newMaxLength: value?.phoneDigits,
    );

    _status = PhoneRegistrationStatus.idle;
    notifyListeners();
  }

  bool validateForm() {
    bool isFormValid = formKey.currentState?.validate() ?? false;

     phoneValidator.validateField();

    if (!phoneValidator.isValid) {
      isFormValid = false;
    }

    if (selectedCountry == null) {
      isFormValid = false;
    }

    if (!isFormValid) {
      _status = PhoneRegistrationStatus.errorValidation;
      notifyListeners();
    }

    return isFormValid;
  }

  Future<void> submit() async {
    if (!validateForm()) return;

    _status = PhoneRegistrationStatus.loading;
    notifyListeners();

    try {
      final success = await authService.sendOtp(
        entryNumber: selectedCountry!.entryNumber,
        phone: phoneValidator.controller.text.trim(),
      );

      if (success) {
        _status = PhoneRegistrationStatus.success;
      } else {
        _status = PhoneRegistrationStatus.errorRequest;
      }
    } catch (_) {
      _status = PhoneRegistrationStatus.errorUnexpected;
    }

    notifyListeners();
  }

  int maxDigitsForCountry(CountryModel? c) {
    return c?.phoneDigits ?? 8; // fallback
  }

  void reset() {
    _status = PhoneRegistrationStatus.idle;
    notifyListeners();
  }

  @override
  void dispose() {
    phoneValidator.dispose();
    super.dispose();
  }
}
