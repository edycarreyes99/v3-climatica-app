import 'dart:io';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/gender_enum.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';

enum UpdateUserInfoState {
  idle,
  loading,
  loaded,
  success,
  successOffline,
  error,
}

class UpdateUserInfoScreenProvider extends ChangeNotifier {
  UpdateUserInfoState _status = UpdateUserInfoState.idle;

  UpdateUserInfoState get status => _status;

  final MainProvider _mainProvider = locator<MainProvider>();
  final UserService _userService = locator<UserService>();

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController birthDayController = TextEditingController();
  final TextEditingController departmentController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController dpiController = TextEditingController();

  GenderEnum? selectedGender;

  File? profileImage;
  List<DepartmentModel> departments = [];
  bool isGlobalUser = false;
  UserModel? currentUser;

  int? _departmentIdValue;

  int? get departmentIdValue => _departmentIdValue;

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    birthDayController.dispose();
    departmentController.dispose();
    emailController.dispose();
    dpiController.dispose();
    super.dispose();
  }

  Future<void> loadInitialData() async {
    _status = UpdateUserInfoState.loading;
    notifyListeners();

    try {
      departments = _mainProvider.departments;
      currentUser = await _userService.getUser();

      if (currentUser != null) {
        isGlobalUser = currentUser!.userTypeId == 1;

        firstNameController.text = currentUser!.firstName;
        lastNameController.text = currentUser!.lastName;
        birthDayController.text = currentUser!.birthDate ?? '';
        emailController.text = currentUser!.email ?? '';
        dpiController.text = currentUser!.dpi ?? '';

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

  Future<bool> saveUser() async {
    _status = UpdateUserInfoState.loading;
    notifyListeners();

    try {
      final userToUpdate = UserModel(
        userId: currentUser!.userId,
        firstName: firstNameController.text,
        lastName: lastNameController.text,
        userTypeId: currentUser!.userTypeId,
        userOnboardingState: currentUser!.userOnboardingState,
        gender: selectedGender,
        birthDate: birthDayController.text,
        departmentId: _departmentIdValue,
        email: emailController.text,
        dpi: (!isGlobalUser) ? dpiController.text : null,
        profileImageUrl: currentUser!.profileImageUrl,
      );

      final result = await _userService.updateProfile(
        userToUpdate,
        image: profileImage,
      );

      if (result) {
        await _mainProvider.loadInitialData();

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
