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
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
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

class ChooseFarmLocationScreenProvider extends ChangeNotifier {
  ChooseFarmLocationScreenStateEnum _status =
      ChooseFarmLocationScreenStateEnum.idle;

  ChooseFarmLocationScreenStateEnum get status => _status;

  bool get isLoading =>
      _status == ChooseFarmLocationScreenStateEnum.loadingLocation ||
      _status == ChooseFarmLocationScreenStateEnum.loadingInitialData;

  List<DepartmentModel> _allDepartments = [];
  List<DepartmentModel> _filteredDepartments = [];

  List<DepartmentModel> get filteredDepartments => _filteredDepartments;

  LatLng? _currentLocation;
  LatLng? selectedLocation;

  LatLng? get currentLocation => _currentLocation;

  int? measurementUnit;
  int? farmTenure;
  DepartmentModel? selectedDepartment;

  final FarmService _farmService = locator<FarmService>();
  final MainProvider _mainProvider = locator<MainProvider>();

  final TextEditingController farmNameController = TextEditingController();
  final TextEditingController farmPlantingAreaController =
      TextEditingController();
  final usersService = locator<UserService>();

  static const double MAX_HECTARE_AREA = 5000.0;
  static const double MAX_BLOCK_AREA = 12355.0;

  double maxAreaLimit = MAX_HECTARE_AREA;

  List<MeasurementUnitModel> _measurementUnits = [];

  List<MeasurementUnitModel> get measurementUnits => _measurementUnits;

  List<LandTenureModel> _landTenures = [];

  List<LandTenureModel> get landTenures => _landTenures;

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
      _allDepartments = _mainProvider.departments;
      _measurementUnits = _mainProvider.measurementUnits;
      _landTenures = _mainProvider.landTenures;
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
      if (selectedLocation == null ||
          farmNameController.text.isEmpty ||
          farmPlantingAreaController.text.isEmpty ||
          measurementUnit == null ||
          farmTenure == null) {
        _status = ChooseFarmLocationScreenStateEnum.validateError;
        notifyListeners();
        return false;
      }

      _status = ChooseFarmLocationScreenStateEnum.loading;
      notifyListeners();

      if (!await NetworkUtil.hasConnection()) {
        _status = ChooseFarmLocationScreenStateEnum.noInternet;
        notifyListeners();
        return false;
      }

      final farm = FarmInsert(
        latitude: selectedLocation!.latitude,
        longitude: selectedLocation!.longitude,
        name: farmNameController.text,
        plantingArea: double.parse(farmPlantingAreaController.text),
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

  void setFarmAreaMaxLimit(MeasurementUnitModel unit) {
    if (unit.abbreviation == 'HA') {
      maxAreaLimit = MAX_HECTARE_AREA;
    } else {
      maxAreaLimit = MAX_BLOCK_AREA;
    }
    notifyListeners();
  }
}
