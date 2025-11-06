import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/api/services/auth_service.dart';
import 'package:v3_climatica_app/domain/models/country_model.dart';
import 'package:v3_climatica_app/domain/providers/country_provider.dart';
import 'package:v3_climatica_app/domain/repositories/auth_repository.dart';
import 'package:v3_climatica_app/domain/validators/text_field_validator.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/shared_preferences.dart';

enum PhoneRegistrationStatus {
  idle,
  invalidForm,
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

  final _authRepository = locator<AuthRepository>();

  PhoneRegistrationProvider({
    required String phoneEmptyMessage,
    required String phoneMinLengthMessage,
    required String phoneMaxLengthMessage,
    required String phoneInvalidMessage,
  }) {
    phoneValidator = TextFieldValidator(
      emptyMessage: phoneEmptyMessage,
      shortMessage: phoneMinLengthMessage,
      longMessage: phoneMaxLengthMessage,
      invalidMessage: phoneInvalidMessage,
      pattern: RegExp(r'^[0-9]+$'),
      minLength: 8,
      maxLength: 8,
    );
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final countryProvider = locator<CountryProvider>();
    await countryProvider.loadCountries();
    countries = countryProvider.countries;
    notifyListeners();
  }

  void changeCountry(CountryModel? value) {
    selectedCountry = value;
    phoneValidator.controller.clear();
    phoneValidator.updateRules(
      newMinLength: value?.phoneDigits,
      newMaxLength: value?.phoneDigits,
    );
    _status = PhoneRegistrationStatus.idle;
    notifyListeners();
  }

  bool validateForm() {
    bool isValid = true;
    formKey.currentState!.validate();// trigger validators

    phoneValidator.validateField();
    if (!phoneValidator.isValid) {
      isValid = false;
    }

    if (selectedCountry == null) {
      isValid = false;
    }

    if (!isValid) {
      _status = PhoneRegistrationStatus.errorValidation;
      notifyListeners();
    }

    return isValid;
  }

  Future<void> submit() async {
    if (!validateForm()) return;

    _status = PhoneRegistrationStatus.loading;
    notifyListeners();

    try {

      final countryCode = selectedCountry!.phoneCode;
      final phone = phoneValidator.controller.text.trim();

      final success = await _authRepository.sendOtp(
        countryCode: countryCode,
        phone: phone,
      );

      // simulate success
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

  @override
  void dispose() {
    phoneValidator.dispose();
    super.dispose();
  }
}
