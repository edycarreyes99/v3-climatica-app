import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/core/validators/text_field_validator.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/models/land_tenure_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/measurement_unit_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/domain/services/farm_crop_service.dart';
import 'package:v3_climatica_app/domain/services/farm_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/farm_pasture_service.dart';
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/domain/services/land_tenure_service.dart';
import 'package:v3_climatica_app/domain/services/measurement_unit_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum FarmScreenStateEnum {
  idle,
  loadingLocation,
  loadingInitialData,
  loadingEditFarm,
  loading,
  loaded,
  success,
  noInternet,
  validateError,
  error,
}

class FarmProvider extends ChangeNotifier {
  FarmProvider() {
    // ✅ Inicialización por defecto para evitar LateInitializationError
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
  final FarmCropService farmCropService = locator<FarmCropService>();
  final FarmLivestockService farmLivestockService =
      locator<FarmLivestockService>();
  final FarmPastureService farmPastureService = locator<FarmPastureService>();
  final DepartmentService departmentService = locator<DepartmentService>();

  final usersService = locator<UserService>();
  final measurementUnitService = locator<MeasurementUnitService>();
  final landTenureService = locator<LandTenureService>();

  late TextFieldValidator farmNameValidator;
  late TextFieldValidator farmAreaValidator;

  List<MeasurementUnitModel> _measurementUnits = [];
  List<LandTenureModel> _landTenures = [];

  LatLng? _currentLocation;
  LatLng? _selectedLocation;
  DepartmentModel? _selectedDepartment;

  LatLng? get selectedLocation => _selectedLocation;
  DepartmentModel? get selectedDepartment => _selectedDepartment;

  set selectedLocation(LatLng? value) {
    _selectedLocation = value;
    notifyListeners();
  }

  set selectedDepartment(DepartmentModel? value) {
    _selectedDepartment = value;
    notifyListeners();
  }

  int? measurementUnit;
  int? farmTenure;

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

  FarmScreenStateEnum _status = FarmScreenStateEnum.idle;
  FarmScreenStateEnum get status => _status;

  List<LandTenureModel> get landTenures => _landTenures;
  List<MeasurementUnitModel> get measurementUnits => _measurementUnits;

  bool get isLoading =>
      _status == FarmScreenStateEnum.loadingLocation ||
      _status == FarmScreenStateEnum.loadingInitialData ||
      _status == FarmScreenStateEnum.loadingEditFarm ||
      _status == FarmScreenStateEnum.loading;

  LatLng? get currentLocation => _currentLocation;

  // ✅ Sigues devolviendo bool (como pediste)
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
    // ✅ Conserva texto actual para no perder lo escrito
    final currentNameText = farmNameValidator.controller.text;
    final currentAreaText = farmAreaValidator.controller.text;

    // ✅ Si tu TextFieldValidator crea controllers, es mejor disponer los anteriores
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
  }

  bool validateForm() {
    bool isFormValid = formKey.currentState?.validate() ?? false;
    farmNameValidator.validateField();
    farmAreaValidator.validateField();

    if (!farmNameValidator.isValid || !farmAreaValidator.isValid) {
      isFormValid = false;
    }

    if (selectedLocation == null ||
        measurementUnit == null ||
        farmTenure == null) {
      isFormValid = false;
    }

    if (!isFormValid) {
      _status = FarmScreenStateEnum.validateError;
      notifyListeners();
    }

    return isFormValid;
  }

  void clearControllers({bool clearProduction = false}) {
    farmNameValidator.controller.clear();
    farmAreaValidator.controller.clear();
    selectedLocation = null;
    selectedDepartment = null;
    measurementUnit = null;
    farmTenure = null;
    if (clearProduction) clearProductions();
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
      _measurementUnits = await measurementUnitService.loadMeasurementUnits();
      _landTenures = await landTenureService.loadLandTenures();
      _status = FarmScreenStateEnum.loaded;
    } catch (_) {
      _status = FarmScreenStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> loadFarmForEdit(int farmId) async {
    _status = FarmScreenStateEnum.loadingEditFarm;
    notifyListeners();

    try {
      if (!await NetworkUtil.hasConnection()) {
        _status = FarmScreenStateEnum.noInternet;
        notifyListeners();
        return;
      }

      final FarmModel? farm = await farmService.loadFarmById(farmId);

      if (farm == null) {
        _status = FarmScreenStateEnum.error;
        notifyListeners();
        return;
      }

      final List<CropModel> crops = await farmCropService.loadFarmCropsByFarmId(
        farmId,
      );
      final List<LivestockModel> livestock = await farmLivestockService
          .loadFarmLivestockByFarmId(farmId);
      final List<PastureModel> pastures = await farmPastureService
          .loadFarmPasturesByFarmId(farmId);

      farmNameValidator.controller.text = farm.name;
      farmAreaValidator.controller.text = farm.plantingArea.toStringAsFixed(2);
      measurementUnit = farm.measurementUnitId;
      farmTenure = farm.landTenureId;

      // ✅ usa setter (ya notifica)
      selectedLocation = LatLng(farm.latitude, farm.longitude);

      if (farm.departmentId != null) {
        selectedDepartment = await departmentService.getDepartmentById(
          farm.departmentId!,
        );
      }

      setFarmProductions(
        crops: crops,
        livestock: livestock,
        pastures: pastures,
      );

      _status = FarmScreenStateEnum.loaded;
      notifyListeners();
    } catch (_) {
      _status = FarmScreenStateEnum.error;
      notifyListeners();
    }
  }

  Future<void> saveFarm(
    String uuid, {
    int? farmId,
    bool updateOnboardingState = false,
  }) async {
    try {
      if (!validateForm()) return;

      _status = FarmScreenStateEnum.loading;
      notifyListeners();

      if (!await NetworkUtil.hasConnection()) {
        _status = FarmScreenStateEnum.noInternet;
        notifyListeners();
        return;
      }

      final farmDto = FarmModel(
        farmId: farmId ?? 0, // 0 is insert
        userId: 0, //No use is insert or update
        latitude: selectedLocation!.latitude,
        longitude: selectedLocation!.longitude,
        name: farmNameValidator.controller.text,
        plantingArea: double.parse(farmAreaValidator.controller.text),
        measurementUnitId: measurementUnit!,
        landTenureId: farmTenure!,
        departmentId: selectedDepartment?.departmentId,
        uuid: uuid,
        departmentName: selectedDepartment?.name,
      );

      List<int> farmCrops = _crops.map((e) => e.cropId).toList();
      List<int> farmLivestock = _livestock.map((e) => e.livestockId).toList();
      List<int> farmPastures = _pastures.map((e) => e.pastureId).toList();

      bool? result;

      if (farmId == null) {
        result = await farmService.insertFarm(
          farmDto,
          farmCrops,
          farmLivestock,
          farmPastures,
        );
      } else {
        result = await farmService.updateFarm(
          farmDto,
          farmCrops,
          farmLivestock,
          farmPastures,
        );
      }

      if (result != true) {
        _status = FarmScreenStateEnum.validateError;
        notifyListeners();
        return;
      }

      savedFarm = result;
      if (updateOnboardingState) {
        final userModel = await usersService.getUser();
        await usersService.updateUserInformation(
          userModel.userTypeId,
          UserOnboardingStateEnum.completed.value,
        );
      }

      _status = FarmScreenStateEnum.success;
      notifyListeners();
    } catch (_) {
      _status = FarmScreenStateEnum.error;
      notifyListeners();
    }
  }

  Future<void> deleteFarm(int farmId) async {
    try {
      _status = FarmScreenStateEnum.loading;
      notifyListeners();

      if (!await NetworkUtil.hasConnection()) {
        _status = FarmScreenStateEnum.noInternet;
        notifyListeners();
        return;
      }

      final result = await farmService.deleteFarm(farmId);
      if (result != true) {
        _status = FarmScreenStateEnum.error;
        notifyListeners();
        return;
      }

      savedFarm = true;
      _status = FarmScreenStateEnum.success;
      notifyListeners();
    } catch (_) {
      _status = FarmScreenStateEnum.error;
      notifyListeners();
    }
  }

  Future<bool> setToCompletedOnboardingState() async {
    try {
      final userModel = await usersService.getUser();
      return await usersService.updateUserInformation(
        userModel.userTypeId,
        UserOnboardingStateEnum.completed.value,
      );
    } catch (_) {
      return false;
    }
  }
}
