import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/core/enums/item_horizontal_type_enum.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/core/validators/text_field_validator.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/measurement_unit_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_service.dart';
import 'package:v3_climatica_app/domain/services/measurement_unit_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum FarmOnboardingStateEnum {
  idle,
  loadingLocation,
  loadingInitialData,
  loading,
  loadedLocation,
  loaded,
  success,
  noInternet,
  validateError,
  error,
}

class FarmOnboardingProvider extends ChangeNotifier {
  FarmOnboardingProvider() {
    farmNameValidator = TextFieldValidator(
      emptyMessage: '',
      minLength: 1,
      maxLength: 50,
      required: true,
    );

    farmAreaValidator = TextFieldValidator(
      emptyMessage: '',
      invalidMessage: '',
      pattern: RegExp(r'^(?!^0+(\.0+)?$)\d+(\.\d{1,2})?$'),
      required: true,
    );
  }

  final formKey = GlobalKey<FormState>();

  final FarmService farmService = locator<FarmService>();
  final DepartmentService departmentService = locator<DepartmentService>();
  final MeasurementUnitService measurementUnitService =
      locator<MeasurementUnitService>();
  final UserService usersService = locator<UserService>();
  final AuthPreferences authPreferences = locator<AuthPreferences>();
  final CropService cropService = locator<CropService>();
  final LivestockService livestockService = locator<LivestockService>();
  final PastureService pastureService = locator<PastureService>();

  late TextFieldValidator farmNameValidator;
  late TextFieldValidator farmAreaValidator;
  String _requiredFieldMessage = '';
  FormFieldValidator<int?>? measurementUnitValidator;

  List<MeasurementUnitModel> _measurementUnits = [];

  List<DepartmentModel> _allDepartments = [];
  List<DepartmentModel> _filteredDepartments = [];

  LatLng? _currentLocation;
  LatLng? _selectedLocation;
  DepartmentModel? _selectedDepartment;

  int? measurementUnit;

  static int typeCrop = ItemHorizontalTypeEnum.crop.value;
  static int typeLivestock = ItemHorizontalTypeEnum.livestock.value;
  static int typePasture = ItemHorizontalTypeEnum.pasture.value;

  List<CropModel> _crops = [];
  List<LivestockModel> _livestock = [];
  List<PastureModel> _pastures = [];

  List<CropModel> get crops => _crops;
  List<LivestockModel> get livestock => _livestock;
  List<PastureModel> get pastures => _pastures;

  List<MeasurementUnitModel> get measurementUnits => _measurementUnits;

  List<DepartmentModel> get filteredDepartments => _filteredDepartments;

  LatLng? get currentLocation => _currentLocation;

  LatLng? get selectedLocation => _selectedLocation;
  set selectedLocation(LatLng? value) {
    _selectedLocation = value;
    notifyListeners();
  }

  DepartmentModel? get selectedDepartment => _selectedDepartment;
  set selectedDepartment(DepartmentModel? value) {
    _selectedDepartment = value;
    notifyListeners();
  }

  FarmOnboardingStateEnum _status = FarmOnboardingStateEnum.idle;
  FarmOnboardingStateEnum get status => _status;

  bool get isLoading =>
      _status == FarmOnboardingStateEnum.loadingLocation ||
      _status == FarmOnboardingStateEnum.loadingInitialData ||
      _status == FarmOnboardingStateEnum.loading;

  bool? savedFarm;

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
    final currentNameText = farmNameValidator.controller.text;
    final currentAreaText = farmAreaValidator.controller.text;
    _requiredFieldMessage = requiredFieldMessage;

    farmNameValidator.dispose();
    farmAreaValidator.dispose();

    farmNameValidator = TextFieldValidator(
      emptyMessage: requiredFieldMessage,
      minLength: 1,
      maxLength: 50,
      required: true,
    )..controller.text = currentNameText;

    farmAreaValidator = TextFieldValidator(
      emptyMessage: requiredFieldMessage,
      invalidMessage: invalidNumberMessage,
      pattern: RegExp(r'^(?!^0+(\.0+)?$)\d+(\.\d{1,2})?$'),
      required: true,
    )..controller.text = currentAreaText;

    measurementUnitValidator = (val) {
      if (val == null) return _requiredFieldMessage;
      return null;
    };
  }

  void clearAll() {
    farmNameValidator.controller.clear();
    farmAreaValidator.controller.clear();
    measurementUnit = null;
    selectedDepartment = null;
    selectedLocation = null;
    _crops.clear();
    _livestock.clear();
    _pastures.clear();
    notifyListeners();
  }

  void setFarmProductions({
    required List<CropModel> crops,
    required List<LivestockModel> livestock,
    required List<PastureModel> pastures,
  }) {
    _crops = List.from(crops);
    _livestock = List.from(livestock);
    _pastures = List.from(pastures);
    notifyListeners();
  }

  void removeProductionItem({required int typeId, required String id}) {
    if (typeId == typeCrop) {
      _crops.removeWhere((e) => e.cropId.toString() == id);
    } else if (typeId == typeLivestock) {
      _livestock.removeWhere((e) => e.livestockId.toString() == id);
    } else if (typeId == typePasture) {
      _pastures.removeWhere((e) => e.pastureId.toString() == id);
    }
    notifyListeners();
  }

  Future<void> fetchInitialData() async {
    _status = FarmOnboardingStateEnum.loadingInitialData;
    notifyListeners();
    try {
      _measurementUnits = await measurementUnitService
          .loadMeasurementUnitsArea();
      _allDepartments = await departmentService.loadDepartments();
      _filteredDepartments = List.from(_allDepartments);

      int? userId = authPreferences.getUserId();

      if (userId != null) {
        _crops = await cropService.loadUserCrop(userId);
        _livestock = await livestockService.loadUserLivestock(userId);
        _pastures = await pastureService.loadUserPasture(userId);
      }
      _status = FarmOnboardingStateEnum.loaded;
    } catch (_) {
      _status = FarmOnboardingStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  void filterDepartments(String query) {
    if (query.trim().isEmpty) {
      _filteredDepartments = List.from(_allDepartments);
    } else {
      _filteredDepartments = _allDepartments
          .where((d) => d.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  Future<LatLng?> getUserLocation() async {
    _status = FarmOnboardingStateEnum.loadingLocation;
    notifyListeners();

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _status = FarmOnboardingStateEnum.validateError;
        notifyListeners();
        return null;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _status = FarmOnboardingStateEnum.validateError;
          notifyListeners();
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _status = FarmOnboardingStateEnum.validateError;
        notifyListeners();
        return null;
      }

      final position = await Geolocator.getCurrentPosition();
      _currentLocation = LatLng(position.latitude, position.longitude);

      // Por defecto selecciona ubicación
      selectedLocation = _currentLocation;

      _status = FarmOnboardingStateEnum.loadedLocation;
      notifyListeners();
      return _currentLocation;
    } catch (_) {
      _status = FarmOnboardingStateEnum.error;
      notifyListeners();
      rethrow;
    }
  }

  bool validateForm() {
    bool isFormValid = formKey.currentState?.validate() ?? false;

    farmNameValidator.validateField();
    farmAreaValidator.validateField();

    if (!farmNameValidator.isValid || !farmAreaValidator.isValid) {
      isFormValid = false;
    }

    if (selectedLocation == null || measurementUnit == null) {
      isFormValid = false;
    }

    if (!isFormValid) {
      _status = FarmOnboardingStateEnum.validateError;
      notifyListeners();
    }

    return isFormValid;
  }

  Future<void> saveFarm(
    String uuid, {
    required bool updateOnboardingState,
  }) async {
    try {
      if (!validateForm()) return;

      _status = FarmOnboardingStateEnum.loading;
      notifyListeners();

      if (!await NetworkUtil.hasConnection()) {
        _status = FarmOnboardingStateEnum.noInternet;
        notifyListeners();
        return;
      }

      final farmDto = FarmModel(
        farmId: 0, // insert only
        userId: 0,
        latitude: selectedLocation!.latitude,
        longitude: selectedLocation!.longitude,
        name: farmNameValidator.controller.text,
        plantingArea: double.parse(farmAreaValidator.controller.text),
        measurementUnitId: measurementUnit!,
        departmentId: selectedDepartment?.departmentId,
        uuid: uuid,
        departmentName: selectedDepartment?.name,
      );

      final List<int> farmCrops = _crops.map((e) => e.cropId).toList();
      final List<int> farmLivestock = _livestock
          .map((e) => e.livestockId)
          .toList();
      final List<int> farmPastures = _pastures.map((e) => e.pastureId).toList();

      final result = await farmService.insertFarm(
        farmDto,
        farmCrops,
        farmLivestock,
        farmPastures,
      );

      if (result != true) {
        _status = FarmOnboardingStateEnum.validateError;
        notifyListeners();
        return;
      }

      savedFarm = result;

      if (updateOnboardingState) {
        final userModel = await usersService.getUser();
        await usersService.updateUserInformation(
          userModel.userTypeId,
          UserOnboardingStateEnum.completed.value,
          resilienceLevelId: userModel.resilienceLevelId,
          resilienceScore: userModel.resilienceScore,
        );
      }

      _status = FarmOnboardingStateEnum.success;
      notifyListeners();
    } catch (_) {
      _status = FarmOnboardingStateEnum.error;
      notifyListeners();
    }
  }

  Future<bool> setToCompletedOnboardingState() async {
    try {
      final userModel = await usersService.getUser();
      return await usersService.updateUserInformation(
        userModel.userTypeId,
        UserOnboardingStateEnum.completed.value,
        resilienceLevelId: userModel.resilienceLevelId,
        resilienceScore: userModel.resilienceScore,
      );
    } catch (_) {
      return false;
    }
  }
}
