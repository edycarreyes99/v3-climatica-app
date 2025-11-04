import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/api/services/auth_service.dart';
import 'package:v3_climatica_app/domain/models/country_model.dart';
import 'package:v3_climatica_app/domain/providers/country_provider.dart';
import 'package:v3_climatica_app/domain/validators/text_field_validator.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/shared_preferences.dart';

enum PhoneRegistrationStatus { idle, invalidForm, loading, success, error }

class PhoneRegistrationProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();

  late TextFieldValidator phoneValidator;
  List<CountryModel> countries = [];
  CountryModel? selectedCountry;

  PhoneRegistrationStatus _status = PhoneRegistrationStatus.idle;
  PhoneRegistrationStatus get status => _status;

  String? countryError;
  String? requestError;

  bool get isLoading => _status == PhoneRegistrationStatus.loading;

  PhoneRegistrationProvider({
    required String phoneEmptyMessage,
    required String phoneShortMessage,
    required String phoneInvalidMessage,
  }) {
    phoneValidator = TextFieldValidator(
      emptyMessage: phoneEmptyMessage,
      shortMessage: phoneShortMessage,
      invalidMessage: phoneInvalidMessage,
      pattern: RegExp(r'^[0-9]+$'), // Only digits
      minLength: 8, // default min length
      maxLength: 8, // default max length
    );

    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final countryProvider = locator<CountryProvider>();
    await countryProvider.loadCountries();
    countries = countryProvider.countries;
    notifyListeners();
  }

  void clearErrors() {
    phoneValidator.error = null;
    countryError = null;
    requestError = null;
    notifyListeners();
  }

  void changeCountry(CountryModel? value) {
    selectedCountry = value;
    phoneValidator.controller.clear();
    phoneValidator.updateRules(
      newMinLength: value?.phoneDigits,
      newMaxLength: value?.phoneDigits,
    );
    clearErrors();
    notifyListeners();
  }

  /// validate the entire form
  bool validateForm(String countryErrorMessage) {
    clearErrors();
    bool isValid = true;

    // if no country selected
    if (selectedCountry == null) {
      countryError = countryErrorMessage;
      isValid = false;
    }

    // if phone is invalid
    phoneValidator.validateField();
    if (!phoneValidator.isValid) {
      isValid = false;
    }

    if (!isValid) {
      _status = PhoneRegistrationStatus.invalidForm;
    }

    notifyListeners();
    return isValid;
  }

  Future<void> submit({required String countryErrorMessage}) async {
    if (!validateForm(countryErrorMessage)) return;

    _status = PhoneRegistrationStatus.loading;
    requestError = null;
    notifyListeners();

    try {
      final phoneCode = selectedCountry!.phoneCode;
      final number = phoneValidator.controller.text.trim();
      final token = await AuthService.verifyOtp(phoneCode, number, "444444");

      if (token != null) {
        final prefs = await AuthPreferences.getInstance();
        await prefs.saveSession(token);
        _status = PhoneRegistrationStatus.success;
      } else {
        requestError = 'Error al verificar el número.';
        _status = PhoneRegistrationStatus.error;
      }
    } catch (e) {
      requestError = 'Error de conexión: $e';
      _status = PhoneRegistrationStatus.error;
    }

    notifyListeners();
  }

  @override
  void dispose() {
    phoneValidator.dispose();
    super.dispose();
  }
}
