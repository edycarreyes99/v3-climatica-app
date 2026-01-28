import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/core/validators/text_field_validator.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_insert.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/models/land_tenure_model.dart';
import 'package:v3_climatica_app/domain/models/measurement_unit_model.dart';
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

  // Recomendado: set reactivo
  LatLng? _selectedLocation;
  LatLng? get selectedLocation => _selectedLocation;
  set selectedLocation(LatLng? value) {
    _selectedLocation = value;
    notifyListeners();
  }

  int? measurementUnit;
  int? farmTenure;
  DepartmentModel? selectedDepartment;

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

  void clearControllers() {
    farmNameValidator.controller.clear();
    farmAreaValidator.controller.clear();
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

  /// ✅ Carga la finca para editar usando farmId
  /// Nota: uso dynamic porque no tengo tu FarmService aquí.
  /// Ajusta el nombre del método si tu servicio usa otro:
  /// - getFarmById(id)
  /// - getFarm(id)
  /// - fetchFarmById(id)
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

      // Esperado en el modelo: name, plantingArea, measurementUnitId,
      // landTenureId, latitude, longitude, departmentId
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
      if (deptId != null) {
        selectedDepartment = _allDepartments.firstWhere(
          (d) => d.departmentId == deptId,
          orElse: () => _allDepartments.first,
        );
      }

      _status = FarmScreenStateEnum.loaded;
      notifyListeners();
    } catch (_) {
      _status = FarmScreenStateEnum.error;
      notifyListeners();
      rethrow;
    }
  }

  /// ✅ Inserta si farmId == null, actualiza si farmId != null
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

      final farmDto = FarmInsert(
        latitude: selectedLocation!.latitude,
        longitude: selectedLocation!.longitude,
        name: farmNameValidator.controller.text,
        plantingArea: double.parse(farmAreaValidator.controller.text),
        measurementUnitId: measurementUnit!,
        landTenureId: farmTenure!,
        departmentId: selectedDepartment?.departmentId,
        uuid: uuid,
      );

      bool result;

      if (farmId == null) {
        result = await _farmService.insertFarm(farmDto);
      } else {
        // ====== UPDATE (ajusta aquí si tu método se llama distinto) ======
        final dynamic svc = _farmService;
        try {
          // forma común: updateFarm(id, dto)
          result = await svc.updateFarm(farmId, farmDto);
        } catch (_) {
          // alternativa: updateFarm(dto) con id dentro (si tu dto es otro)
          result = await svc.updateFarm(farmDto);
        }
      }

      if (!result) {
        _status = FarmScreenStateEnum.validateError;
        notifyListeners();
        return false;
      }

      // Solo si se pide (onboarding)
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
