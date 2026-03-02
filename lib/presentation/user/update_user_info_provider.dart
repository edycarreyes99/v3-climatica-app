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
      maxLength: 50,
      required: true,
    );

    lastNameValidator = TextFieldValidator(
      emptyMessage: requiredFieldMessage,
      minLength: 1,
      maxLength: 50,
      required: true,
    );

    birthDayValidator = TextFieldValidator(emptyMessage: requiredFieldMessage);

    emailValidator = TextFieldValidator(
      emptyMessage: requiredFieldMessage,
      pattern: RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$'),
      maxLength: 50,
      invalidMessage: invalidEmailMessage,
    );

    dpiValidator = TextFieldValidator(
      emptyMessage: requiredFieldMessage,
      pattern: RegExp(r'^[a-zA-Z0-9]+$'),
      maxLength: 20,
      invalidMessage: invalidDpiMessage,
    );

    genreValidator = TextFieldValidator(emptyMessage: requiredFieldMessage);
    departmentValidator = TextFieldValidator(
      emptyMessage: requiredFieldMessage,
    );
  }

  Future<void> loadInitialData(BuildContext context) async {
    final prefs = locator<AuthPreferences>();
    _status = UpdateUserInfoState.loading;
    notifyListeners();
    isGlobalUser = prefs.getIsGlobalAPP();
    try {
      final l10n = AppLocalizations.of(context)!;
      departments = await _departmentService.loadDepartments();
      currentUser = await _userService.getUser();
      selectedGender = null;
      
      if (currentUser != null) {
        firstNameValidator.controller.text = currentUser!.firstName;
        lastNameValidator.controller.text = currentUser!.lastName;

        if (currentUser!.birthDate != null &&
            currentUser!.birthDate!.isNotEmpty) {
          try {
            final date = DateTime.parse(currentUser!.birthDate!);
            birthDayValidator.controller.text = DateFormat(
              'dd/MM/yyyy',
            ).format(date);
          } catch (e) {
            birthDayValidator.controller.text = '';
          }
        } else {
          birthDayValidator.controller.text = '';
        }

        emailValidator.controller.text = currentUser!.email ?? '';
        dpiValidator.controller.text = currentUser!.dpi ?? '';

        if (currentUser!.gender != null) {
          selectedGender = GenderEnum.fromValue(currentUser!.gender);

          if (selectedGender == GenderEnum.male) {
            genreValidator.controller.text = l10n.manageUserInfoMaleGender;
          } else if (selectedGender == GenderEnum.female) {
            genreValidator.controller.text = l10n.manageUserInfoFemaleGender;
          }
        } else {
          selectedGender = null;
          genreValidator.controller.text = '';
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
    } else {
      genreValidator.controller.text = '';
    }
    notifyListeners();
  }

  void setDepartment(int id) {
    selectedDepartment = id;
    try {
      final department = departments.firstWhere((d) => d.departmentId == id);
      departmentValidator.controller.text = department.name;
    } catch (_) {}

    notifyListeners();
  }

  void setImage(File image) {
    profileImage = image;
    notifyListeners();
  }

  bool validateForm() {
    bool isValid = true;

    if (firstNameValidator.validate(firstNameValidator.controller.text) !=
        null) {
      isValid = false;
    }
    if (lastNameValidator.validate(lastNameValidator.controller.text) != null) {
      isValid = false;
    }
    if (emailValidator.validate(emailValidator.controller.text) != null) {
      isValid = false;
    }
    if (!isGlobalUser &&
        dpiValidator.validate(dpiValidator.controller.text) != null) {
      isValid = false;
    }
    if (birthDayValidator.validate(birthDayValidator.controller.text) != null) {
      isValid = false;
    }
    if (genreValidator.validate(genreValidator.controller.text) != null) {
      isValid = false;
    }
    if (departmentValidator.validate(departmentValidator.controller.text) !=
        null) {
      isValid = false;
    }

    if (!isValid) {
      _status = UpdateUserInfoState.validateError;
      notifyListeners();

      return false;
    }

    return true;
  }

  Future<bool> updateUser() async {
    if (!validateForm()) {
      return false;
    }

    _status = UpdateUserInfoState.loading;
    notifyListeners();

    try {
      String? birthDateString;
      if (birthDayValidator.controller.text.isNotEmpty) {
        final dateFormat = DateFormat('dd/MM/yyyy');
        try {
          final date = dateFormat.parseStrict(
            birthDayValidator.controller.text,
          );
          birthDateString = date.toIso8601String().split('T')[0];
        } catch (_) {}
      }

      final userToUpdate = UserModel(
        userId: currentUser!.userId,
        phoneNumber: currentUser!.phoneNumber,
        firstName: firstNameValidator.controller.text,
        lastName: lastNameValidator.controller.text,
        userTypeId: currentUser!.userTypeId,
        userOnboardingState: currentUser!.userOnboardingState,
        gender: selectedGender?.value,
        birthDate: birthDateString,
        departmentId: selectedDepartment,
        email: emailValidator.controller.text.isNotEmpty
            ? emailValidator.controller.text
            : null,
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
      notifyListeners();
      return false;
    }
  }
}
