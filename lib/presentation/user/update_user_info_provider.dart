import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:v3_climatica_app/core/enums/gender_enum.dart';
import 'package:v3_climatica_app/core/validators/text_field_validator.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';

enum UpdateUserInfoState {
  idle,
  loading,
  loaded,
  success,
  successOffline,
  validateError,
  error,
}

class UpdateUserInfoProvider extends ChangeNotifier {
  UpdateUserInfoState _status = UpdateUserInfoState.idle;

  UpdateUserInfoState get status => _status;

  final DepartmentService _departmentService = locator<DepartmentService>();
  final UserService _userService = locator<UserService>();

  late TextFieldValidator firstNameValidator;
  late TextFieldValidator lastNameValidator;
  late TextFieldValidator birthDayValidator;
  late TextFieldValidator emailValidator;
  late TextFieldValidator dpiValidator;
  late TextFieldValidator genreValidator;
  late TextFieldValidator departmentValidator;

  GenderEnum? selectedGender;
  File? profileImage;
  List<DepartmentModel> departments = [];
  bool isGlobalUser = false;
  UserModel? currentUser;
  int? selectedDepartment;
  String phoneNumber = '';

  @override
  void dispose() {
    firstNameValidator.dispose();
    lastNameValidator.dispose();
    birthDayValidator.dispose();
    emailValidator.dispose();
    dpiValidator.dispose();
    genreValidator.dispose();
    departmentValidator.dispose();
    super.dispose();
  }

  void configureValidators({
    required String requiredFieldMessage,
    required String invalidEmailMessage,
    required String invalidDpiMessage,
  }) {
    firstNameValidator = TextFieldValidator(
      emptyMessage: requiredFieldMessage,
      minLength: 1,
    );

    lastNameValidator = TextFieldValidator(
      emptyMessage: requiredFieldMessage,
      minLength: 1,
    );

    birthDayValidator = TextFieldValidator(emptyMessage: requiredFieldMessage);

    emailValidator = TextFieldValidator(
      emptyMessage: requiredFieldMessage,
      pattern: RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$'),
      invalidMessage: invalidEmailMessage,
    );

    dpiValidator = TextFieldValidator(
      emptyMessage: requiredFieldMessage,
      pattern: RegExp(r'^[0-9]+$'),
      invalidMessage: invalidDpiMessage,
    );

    genreValidator = TextFieldValidator(emptyMessage: requiredFieldMessage);
    departmentValidator = TextFieldValidator(
      emptyMessage: requiredFieldMessage,
    );
  }

  Future<void> loadInitialData(BuildContext context) async {
    final prefs = locator<AuthPreferences>();
    phoneNumber = prefs.getPhoneNumber() ?? '';
    _status = UpdateUserInfoState.loading;
    notifyListeners();

    try {
      final l10n = AppLocalizations.of(context)!;
      departments = await _departmentService.loadDepartments();
      currentUser = await _userService.getUser();

      if (currentUser != null) {
        isGlobalUser = currentUser!.userTypeId == 1;

        firstNameValidator.controller.text = currentUser!.firstName;
        lastNameValidator.controller.text = currentUser!.lastName;

        if (currentUser!.birthDate != null) {
          birthDayValidator.controller.text = DateFormat(
            'dd/MM/yyyy',
          ).format(DateTime.parse(currentUser!.birthDate!));
        } else {
          birthDayValidator.controller.text = '';
        }

        emailValidator.controller.text = currentUser!.email ?? '';
        dpiValidator.controller.text = currentUser!.dpi ?? '';

        if (currentUser!.gender != null) {
          selectedGender = currentUser!.gender;

          if (selectedGender == GenderEnum.male) {
            genreValidator.controller.text = l10n.manageUserInfoMaleGender;
          } else if (selectedGender == GenderEnum.female) {
            genreValidator.controller.text = l10n.manageUserInfoFemaleGender;
          }
        }

        selectedDepartment = currentUser!.departmentId;
        if (selectedDepartment != null && selectedDepartment! > 0) {
          try {
            final department = departments.firstWhere(
                  (d) => d.departmentId == selectedDepartment,
            );
            departmentValidator.controller.text = department.name;
          } catch (_) {
            selectedDepartment = null;
            departmentValidator.controller.text = '';
          }
        }
      }

      _status = UpdateUserInfoState.loaded;
    } catch (e) {
      _status = UpdateUserInfoState.error;
    } finally {
      notifyListeners();
    }
  }

  void setGender(GenderEnum? value, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    selectedGender = value;
    if (value == GenderEnum.male) {
      genreValidator.controller.text = l10n.manageUserInfoMaleGender;
    } else if (value == GenderEnum.female) {
      genreValidator.controller.text = l10n.manageUserInfoFemaleGender;
    }
    genreValidator.clearIfValid();
    notifyListeners();
  }

  void setDepartment(int id) {
    selectedDepartment = id;
    try {
      final department = departments.firstWhere((d) => d.departmentId == id);
      departmentValidator.controller.text = department.name;
      departmentValidator.clearIfValid();
    } catch (_) {}

    notifyListeners();
  }

  void setImage(File image) {
    profileImage = image;
    notifyListeners();
  }

  bool validateForm() {
    bool isValid = true;

    firstNameValidator.validateField();
    if (!firstNameValidator.isValid) isValid = false;

    lastNameValidator.validateField();
    if (!lastNameValidator.isValid) isValid = false;

    emailValidator.validateField();
    if (!emailValidator.isValid) isValid = false;

    birthDayValidator.validateField();
    if (!birthDayValidator.isValid) isValid = false;

    genreValidator.validateField();
    if (!genreValidator.isValid) isValid = false;

    departmentValidator.validateField();
    if (!departmentValidator.isValid) isValid = false;

    if (!isGlobalUser && dpiValidator.controller.text.isNotEmpty) {
      dpiValidator.validateField();
      if (!dpiValidator.isValid) isValid = false;
    }

    if (!isValid) {
      _status = UpdateUserInfoState.validateError;
      notifyListeners();
    }

    return isValid;
  }

  Future<bool> updateUser() async {
    if (!validateForm()) return false;

    _status = UpdateUserInfoState.loading;
    notifyListeners();

    try {
      final dateFormat = DateFormat('dd/MM/yyyy');

      final userToUpdate = UserModel(
        userId: currentUser!.userId,
        firstName: firstNameValidator.controller.text,
        lastName: lastNameValidator.controller.text,
        userTypeId: currentUser!.userTypeId,
        userOnboardingState: currentUser!.userOnboardingState,
        gender: selectedGender,
        birthDate: dateFormat
            .tryParseStrict(birthDayValidator.controller.text)
            .toString(),
        departmentId: selectedDepartment,
        email: emailValidator.controller.text,
        dpi: (!isGlobalUser) ? dpiValidator.controller.text : null,
        profileImageUrl: currentUser!.profileImageUrl,
      );

      final result = await _userService.updateProfile(
        userToUpdate,
        image: profileImage,
      );

      if (result) {
        _status = UpdateUserInfoState.success;
        notifyListeners();
        return true;
      } else {
        _status = UpdateUserInfoState.error;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _status = UpdateUserInfoState.error;
      print('error al actualizar usuario: $e');
      notifyListeners();
      return false;
    }
  }
}