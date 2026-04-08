import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:v3_climatica_app/domain/enum/soil_descriptor_tab_enum.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/data/api/controllers/location_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/location/location_insert_dto.dart';
import 'package:v3_climatica_app/domain/models/location_model.dart';
import 'package:v3_climatica_app/domain/services/location_service.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/presentation/location/models/location_result_model.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/presentation/location/location_provider.dart';

enum SoilDescriptorStateEnum { idle, loading, loaded, processing, error }

class SoilDescriptorProvider extends ChangeNotifier {
  final _locationService = locator<LocationService>();
  final _locationController = locator<LocationController>();
  final _userService = locator<UserService>();

  int? _userId;
  int _userTypeId = 1;

  SoilDescriptorProvider() {
    _locationService.addListener(_onLocationServiceChanged);
  }

  @override
  void dispose() {
    _locationService.removeListener(_onLocationServiceChanged);
    super.dispose();
  }

  SoilDescriptorTabEnum _selectedTab = SoilDescriptorTabEnum.locations;
  SoilDescriptorTabEnum get selectedTab => _selectedTab;

  SoilDescriptorStateEnum _status = SoilDescriptorStateEnum.idle;
  SoilDescriptorStateEnum get status => _status;

  List<LocationModel> _locations = [];
  List<LocationModel> get locations => _locations;

  int get userTypeId => _userTypeId;
  int? get userId => _userId;

  void selectTab(SoilDescriptorTabEnum tab) {
    _selectedTab = tab;
    notifyListeners();
  }

  Future<void> fetchInitialData() async {
    try {
      final user = await _userService.getUser();
      _userId = user.userId;
      _userTypeId = user.userTypeId;
    } catch (_) {
      _status = SoilDescriptorStateEnum.error;
      notifyListeners();
      return;
    }

    if (_userId == null) return;

    _status = SoilDescriptorStateEnum.loading;
    notifyListeners();

    try {
      _locations = await _locationService.getAllByUserId(_userId!);
      _status = SoilDescriptorStateEnum.loaded;
    } catch (_) {
      _status = SoilDescriptorStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> _onLocationServiceChanged() async {
    if (_userId == null) return;

    try {
      _locations = await _locationService.getAllByUserId(_userId!);
      notifyListeners();
    } catch (_) {
      notifyListeners();
    }
  }

  Future<int?> handleLocationResult(LocationResultModel result) async {
    if (_userId == null) return null;

    _status = SoilDescriptorStateEnum.processing;
    notifyListeners();

    try {
      final existingLocation = await _locationService.getByLatLang(
        result.position.latitude,
        result.position.longitude,
      );

      if (existingLocation != null) {
        _status = SoilDescriptorStateEnum.loaded;
        notifyListeners();
        return existingLocation.locationId;
      }

      final uuid = const Uuid().v4();
      final dto = LocationInsertDto(
        latitude: result.position.latitude,
        longitude: result.position.longitude,
        departmentId: result.department?.departmentId,
        uuid: uuid,
      );

      final response = await _locationController.insert(dto);

      if (response.success && response.data != null) {
        final newLocation = LocationModel(
          locationId: response.data!.locationId,
          name: response.data!.name,
          latitude: result.position.latitude,
          longitude: result.position.longitude,
          plantingArea: response.data!.plantingArea,
          measurementUnitId: response.data!.measurementUnit,
          departmentId: result.department?.departmentId ?? 0,
          countryId: response.data!.countryId,
          userId: _userId!,
          uuid: uuid,
          status: response.data!.status,
        );

        await _locationService.insert(newLocation);
        await locator<FarmProvider>().reloadLocations();
        await fetchInitialData();
        return newLocation.locationId;
      }

      _status = SoilDescriptorStateEnum.error;
      return null;
    } catch (_) {
      _status = SoilDescriptorStateEnum.error;
      return null;
    } finally {
      _status = SoilDescriptorStateEnum.loaded;
      notifyListeners();
    }
  }

  Future<bool> checkInternetConnection(AppLocalizations l10n) async {
    final hasConnection = await NetworkUtil.hasConnection();
    if (!hasConnection) {
      final notif = locator<NotificationService>();
      notif.showValidationError(
        title: l10n.noInternet,
        message: l10n.noInternetMessage,
        button: l10n.accept,
      );
    }
    return hasConnection;
  }

  Future<LatLng?> handleCurrentLocation() async {
    final locationProvider = locator<LocationProvider>();
    return await locationProvider.getUserLocation();
  }
}
