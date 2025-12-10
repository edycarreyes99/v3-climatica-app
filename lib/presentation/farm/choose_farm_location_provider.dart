import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_insert.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/models/land_tenure_model.dart';
import 'package:v3_climatica_app/domain/models/measurement_unit_model.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/domain/services/land_tenure_service.dart';
import 'package:v3_climatica_app/domain/services/measurement_unit_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/domain/validators/text_field_validator.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';

enum ChooseFarmLocationScreenStateEnum {
  idle,
  loadingLocation,
  loadingInitialData,
  loading,
  loaded,
  noInternet,
  validateError,
  error,
}

class ChooseFarmLocationProvider extends ChangeNotifier {
  final FarmService _farmService = locator<FarmService>();
  final MainProvider _mainProvider = locator<MainProvider>();
  final usersService = locator<UserService>();
  final departmentService = locator<DepartmentService>();
  final measurementUnitService = locator<MeasurementUnitService>();
  final landTenureService = locator<LandTenureService>();

  late TextFieldValidator farmNameValidator;
  late TextFieldValidator farmAreaValidator;

  List<DepartmentModel> _allDepartments = [];
  List<DepartmentModel> _filteredDepartments = [];
  List<MeasurementUnitModel> _measurementUnits = [];
  List<LandTenureModel> _landTenures = [];

  LatLng? _currentLocation;
  LatLng? selectedLocation;

  int? measurementUnit;
  int? farmTenure;
  DepartmentModel? selectedDepartment;

  ChooseFarmLocationScreenStateEnum _status =
      ChooseFarmLocationScreenStateEnum.idle;

  List<LandTenureModel> get landTenures => _landTenures;

  List<MeasurementUnitModel> get measurementUnits => _measurementUnits;

  ChooseFarmLocationScreenStateEnum get status => _status;

  bool get isLoading =>
      _status == ChooseFarmLocationScreenStateEnum.loadingLocation ||
      _status == ChooseFarmLocationScreenStateEnum.loadingInitialData;

  List<DepartmentModel> get filteredDepartments => _filteredDepartments;

  LatLng? get currentLocation => _currentLocation;

  @override
  void dispose() {
    farmNameValidator.dispose();
    farmAreaValidator.dispose();
    super.dispose();
  }

  void configureValidators({
    required String requiredFieldMessage,
    required String invalidNumberMessage,
  }) {
    farmNameValidator = TextFieldValidator(
      emptyMessage: requiredFieldMessage,
      minLength: 1,
      maxLength: 50,
    );

    farmAreaValidator = TextFieldValidator(
      emptyMessage: requiredFieldMessage,
      invalidMessage: invalidNumberMessage,
      pattern: RegExp(r'^(?!^0+(\.0+)?$)\d+(\.\d{1,2})?$'),
    );
  }

  bool validateForm() {
    bool isValid = true;

    farmNameValidator.validateField();
    if (!farmNameValidator.isValid) isValid = false;

    farmAreaValidator.validateField();
    if (!farmAreaValidator.isValid) isValid = false;

    if (selectedLocation == null ||
        measurementUnit == null ||
        farmTenure == null) {
      isValid = false;
    }

    if (!isValid) {
      _status = ChooseFarmLocationScreenStateEnum.validateError;
      notifyListeners();
    }

    return isValid;
  }

  void clearControllers() {
    farmNameValidator.controller.clear();
    farmAreaValidator.controller.clear();
  }

  Future<LatLng?> getUserLocation() async {
    _status = ChooseFarmLocationScreenStateEnum.loadingLocation;
    notifyListeners();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _status = ChooseFarmLocationScreenStateEnum.validateError;
        notifyListeners();
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _status = ChooseFarmLocationScreenStateEnum.validateError;
          notifyListeners();
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _status = ChooseFarmLocationScreenStateEnum.validateError;
        notifyListeners();
        return null;
      }

      Position position = await Geolocator.getCurrentPosition();

      _currentLocation = LatLng(position.latitude, position.longitude);
      _status = ChooseFarmLocationScreenStateEnum.loaded;
      notifyListeners();

      return _currentLocation;
    } catch (error) {
      _status = ChooseFarmLocationScreenStateEnum.error;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> fetchInitialData() async {
    _status = ChooseFarmLocationScreenStateEnum.loadingInitialData;
    notifyListeners();

    try {
      await _mainProvider.loadInitialData();
      _allDepartments = await departmentService.loadDepartments();
      _measurementUnits = await measurementUnitService.loadMeasurementUnits();
      _landTenures = await landTenureService.loadLandTenures();
      _filteredDepartments = List.from(_allDepartments);
      _status = ChooseFarmLocationScreenStateEnum.loaded;
    } catch (error) {
      _status = ChooseFarmLocationScreenStateEnum.error;
      rethrow;
    } finally {
      notifyListeners();
    }
  }

  void filterDepartments(String query) {
    if (query.isEmpty) {
      _filteredDepartments = List.from(_allDepartments);
    } else {
      _filteredDepartments = _allDepartments
          .where(
            (dept) => dept.name.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    }
    notifyListeners();
  }

  Future<bool> saveFarm(String uuid) async {
    try {
      if (!validateForm()) {
        return false;
      }

      _status = ChooseFarmLocationScreenStateEnum.loading;
      notifyListeners();

      if (!await NetworkUtil.hasConnection()) {
        _status = ChooseFarmLocationScreenStateEnum.noInternet;
        notifyListeners();
        return false;
      }

      selectedDepartment ??= _allDepartments.first;

      final farm = FarmInsert(
        latitude: selectedLocation!.latitude,
        longitude: selectedLocation!.longitude,
        name: farmNameValidator.controller.text,
        plantingArea: double.parse(farmAreaValidator.controller.text),
        measurementUnitId: measurementUnit!,
        landTenureId: farmTenure!,
        departmentId: selectedDepartment?.departmentId,
        uuid: uuid,
      );

      final result = await _farmService.insertFarm(farm);

      if (result) {
        UserModel userModel = await usersService.getUser();

        bool userUpdateResult = await usersService.updateUserInformation(
          userModel.userTypeId,
          UserOnboardingStateEnum.completed.value,
        );

        if (!userUpdateResult) {
          _status = ChooseFarmLocationScreenStateEnum.validateError;
          notifyListeners();
          return false;
        }

        _status = ChooseFarmLocationScreenStateEnum.loaded;
        notifyListeners();
        return result;
      }

      _status = ChooseFarmLocationScreenStateEnum.validateError;
      notifyListeners();
      return result;
    } catch (e) {
      _status = ChooseFarmLocationScreenStateEnum.error;
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> setToCompletedOnboardingState() async {
    try {
      UserModel userModel = await usersService.getUser();

      final result = await usersService.updateUserInformation(
        userModel.userTypeId,
        UserOnboardingStateEnum.completed.value,
      );

      return result;
    } catch (e) {
      return false;
    }
  }
}
