import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/gender_enum.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/core/validators/text_field_validator.dart';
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

class UpdateUserInfoScreenProvider extends ChangeNotifier {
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

  final TextEditingController departmentController = TextEditingController();

  GenderEnum? selectedGender;
  File? profileImage;
  List<DepartmentModel> departments = [];
  bool isGlobalUser = false;
  UserModel? currentUser;
  int? _departmentIdValue;

  int? get departmentIdValue => _departmentIdValue;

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

    departmentValidator = TextFieldValidator(emptyMessage: requiredFieldMessage);
  }

  Future<void> loadInitialData() async {
    _status = UpdateUserInfoState.loading;
    notifyListeners();

    try {
      departments = await _departmentService.loadDepartments();
      currentUser = await _userService.getUser();

      if (currentUser != null) {
        isGlobalUser = currentUser!.userTypeId == 1;

        firstNameValidator.controller.text = currentUser!.firstName;
        lastNameValidator.controller.text = currentUser!.lastName;
        birthDayValidator.controller.text = currentUser!.birthDate ?? '';
        emailValidator.controller.text = currentUser!.email ?? '';
        dpiValidator.controller.text = currentUser!.dpi ?? '';

        selectedGender = currentUser!.gender;

        _departmentIdValue = currentUser!.departmentId;
        if (_departmentIdValue != null) {
          departmentController.text = _departmentIdValue.toString();
        }
      }

      _status = UpdateUserInfoState.loaded;
    } catch (e) {
      _status = UpdateUserInfoState.error;
    } finally {
      notifyListeners();
    }
  }

  void setGender(GenderEnum? value) {
    selectedGender = value;
    notifyListeners();
  }

  void setDepartment(int id) {
    _departmentIdValue = id;
    departmentController.text = id.toString();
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

  Future<bool> saveUser() async {
    if (!validateForm()) return false;

    _status = UpdateUserInfoState.loading;
    notifyListeners();

    try {
      final userToUpdate = UserModel(
        userId: currentUser!.userId,
        firstName: firstNameValidator.controller.text,
        lastName: lastNameValidator.controller.text,
        userTypeId: currentUser!.userTypeId,
        userOnboardingState: currentUser!.userOnboardingState,
        gender: selectedGender,
        birthDate: birthDayValidator.controller.text,
        departmentId: _departmentIdValue,
        email: emailValidator.controller.text,
        dpi: (!isGlobalUser) ? dpiValidator.controller.text : null,
        profileImageUrl: currentUser!.profileImageUrl,
      );

      final result = await _userService.updateProfile(
        userToUpdate,
        image: profileImage,
      );

      if (result) {
        departments = await _departmentService.loadDepartments();
        currentUser = await _userService.getUser();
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

  @override
  void dispose() {
    firstNameValidator.dispose();
    lastNameValidator.dispose();
    birthDayValidator.dispose();
    departmentController.dispose();
    emailValidator.dispose();
    dpiValidator.dispose();
    super.dispose();
  }
}