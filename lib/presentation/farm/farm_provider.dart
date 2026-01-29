import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/core/validators/text_field_validator.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_insert.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/models/land_tenure_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/measurement_unit_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/domain/services/land_tenure_service.dart';
import 'package:v3_climatica_app/domain/services/measurement_unit_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum FarmScreenStateEnum {
  idle,
  loadingLocation,
  loadingInitialData,
  loading,
  loaded,
  noInternet,
  validateError,
  error,
}

class FarmProvider extends ChangeNotifier {
  final FarmService _farmService = locator<FarmService>();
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

  // ===== Location =====
  LatLng? _selectedLocation;
  LatLng? get selectedLocation => _selectedLocation;
  set selectedLocation(LatLng? value) {
    _selectedLocation = value;
    notifyListeners();
  }

  int? measurementUnit;
  int? farmTenure;
  DepartmentModel? selectedDepartment;

  // ===== Production selections =====
  // Recomendación estándar:
  // 1 = crops, 2 = livestock, 3 = pastures
  static const int typeCrop = 1;
  static const int typeLivestock = 2;
  static const int typePasture = 3;

  List<CropModel> _crops = [];
  List<LivestockModel> _livestock = [];
  List<PastureModel> _pastures = [];

  List<CropModel> get crops => _crops;
  List<LivestockModel> get livestock => _livestock;
  List<PastureModel> get pastures => _pastures;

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

  void clearProductions() {
    _crops.clear();
    _livestock.clear();
    _pastures.clear();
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

  // ===== UI state =====
  FarmScreenStateEnum _status = FarmScreenStateEnum.idle;

  List<LandTenureModel> get landTenures => _landTenures;
  List<MeasurementUnitModel> get measurementUnits => _measurementUnits;
  FarmScreenStateEnum get status => _status;

  bool get isLoading =>
      _status == FarmScreenStateEnum.loadingLocation ||
      _status == FarmScreenStateEnum.loadingInitialData;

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
      _status = FarmScreenStateEnum.validateError;
      notifyListeners();
    }

    return isValid;
  }

  void clearControllers({bool clearProduction = false}) {
    farmNameValidator.controller.clear();
    farmAreaValidator.controller.clear();
    selectedLocation = null;

    if (clearProduction) {
      clearProductions();
    }
  }

  Future<LatLng?> getUserLocation() async {
    _status = FarmScreenStateEnum.loadingLocation;
    notifyListeners();

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _status = FarmScreenStateEnum.validateError;
        notifyListeners();
        return null;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _status = FarmScreenStateEnum.validateError;
          notifyListeners();
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _status = FarmScreenStateEnum.validateError;
        notifyListeners();
        return null;
      }

      final position = await Geolocator.getCurrentPosition();
      _currentLocation = LatLng(position.latitude, position.longitude);

      _status = FarmScreenStateEnum.loaded;
      notifyListeners();

      return _currentLocation;
    } catch (_) {
      _status = FarmScreenStateEnum.error;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> fetchInitialData() async {
    _status = FarmScreenStateEnum.loadingInitialData;
    notifyListeners();

    try {
      _allDepartments = await departmentService.loadDepartments();
      _measurementUnits = await measurementUnitService.loadMeasurementUnits();
      _landTenures = await landTenureService.loadLandTenures();
      _filteredDepartments = List.from(_allDepartments);
      _status = FarmScreenStateEnum.loaded;
    } catch (_) {
      _status = FarmScreenStateEnum.error;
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
          .where((d) => d.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  /// ⚠️ Esto depende del modelo que devuelve tu API.
  /// Lo dejo como lo tenías: con dynamic para no inventar campos.
  Future<void> loadFarmForEdit(int farmId) async {
    _status = FarmScreenStateEnum.loading;
    notifyListeners();

    try {
      final dynamic svc = _farmService;

      dynamic farm;
      try {
        farm = await svc.getFarmById(farmId);
      } catch (_) {
        farm = await svc.getFarm(farmId);
      }

      farmNameValidator.controller.text = (farm.name ?? '').toString();
      farmAreaValidator.controller.text = (farm.plantingArea ?? '').toString();

      final lat = farm.latitude;
      final lng = farm.longitude;
      if (lat != null && lng != null) {
        selectedLocation = LatLng(lat.toDouble(), lng.toDouble());
      } else {
        selectedLocation = null;
      }

      measurementUnit = farm.measurementUnitId;
      farmTenure = farm.landTenureId;

      final deptId = farm.departmentId;
      if (deptId != null && _allDepartments.isNotEmpty) {
        selectedDepartment = _allDepartments.firstWhere(
          (d) => d.departmentId == deptId,
          orElse: () => _allDepartments.first,
        );
      }

      // ✅ Opcional: si tu API devuelve ids seleccionados
      // farm.farmCrops, farm.farmLivestock, farm.farmPastures
      // aquí podríamos mapearlos a modelos de catálogos si los tuvieras cargados.
      // De momento no lo hago para no inventar.

      _status = FarmScreenStateEnum.loaded;
      notifyListeners();
    } catch (_) {
      _status = FarmScreenStateEnum.error;
      notifyListeners();
      rethrow;
    }
  }

  /// ✅ Inserta si farmId == null, actualiza si farmId != null
  /// ✅ Mandamos farmCrops/farmLivestock/farmPastures en el DTO
  Future<bool> saveFarm(
    String uuid, {
    int? farmId,
    bool updateOnboardingState = false,
  }) async {
    try {
      if (!validateForm()) return false;

      _status = FarmScreenStateEnum.loading;
      notifyListeners();

      if (!await NetworkUtil.hasConnection()) {
        _status = FarmScreenStateEnum.noInternet;
        notifyListeners();
        return false;
      }

      selectedDepartment ??= _allDepartments.isNotEmpty
          ? _allDepartments.first
          : null;

      final cropIds = _crops.map((e) => e.cropId).toList();
      final livestockIds = _livestock.map((e) => e.livestockId).toList();
      final pastureIds = _pastures.map((e) => e.pastureId).toList();

      final farmDto = FarmInsert(
        latitude: selectedLocation!.latitude,
        longitude: selectedLocation!.longitude,
        name: farmNameValidator.controller.text,
        plantingArea: double.parse(farmAreaValidator.controller.text),
        measurementUnitId: measurementUnit!,
        landTenureId: farmTenure!,
        departmentId: selectedDepartment?.departmentId,
        uuid: uuid,
        farmCrops: cropIds,
        farmLivestock: livestockIds,
        farmPastures: pastureIds,
      );

      bool result;

      if (farmId == null) {
        result = await _farmService.insertFarm(farmDto);
      } else {
        // Ajusta si tu service tiene firma diferente.
        // Mantengo try/catch por si updateFarm recibe (id, dto) o solo (dto).
        final dynamic svc = _farmService;
        try {
          result = await svc.updateFarm(farmId, farmDto);
        } catch (_) {
          result = await svc.updateFarm(farmDto);
        }
      }

      if (!result) {
        _status = FarmScreenStateEnum.validateError;
        notifyListeners();
        return false;
      }

      if (updateOnboardingState) {
        final userModel = await usersService.getUser();
        final updated = await usersService.updateUserInformation(
          userModel.userTypeId,
          UserOnboardingStateEnum.completed.value,
        );
        if (!updated) {
          _status = FarmScreenStateEnum.validateError;
          notifyListeners();
          return false;
        }
      }

      _status = FarmScreenStateEnum.loaded;
      notifyListeners();
      return true;
    } catch (_) {
      _status = FarmScreenStateEnum.error;
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> setToCompletedOnboardingState() async {
    try {
      final userModel = await usersService.getUser();
      final result = await usersService.updateUserInformation(
        userModel.userTypeId,
        UserOnboardingStateEnum.completed.value,
      );
      return result;
    } catch (_) {
      return false;
    }
  }
}
