import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum LocationScreenStateEnum {
  idle,
  loadingLocation,
  loadingInitialData,
  loading,
  loaded,
  noInternet,
  validateError,
  error,
}

class LocationProvider extends ChangeNotifier {
  final usersService = locator<UserService>();
  final departmentService = locator<DepartmentService>();

  List<DepartmentModel> _allDepartments = [];
  List<DepartmentModel> _filteredDepartments = [];

  LatLng? _currentLocation;

  LatLng? _selectedLocation;
  LatLng? get selectedLocation => _selectedLocation;
  set selectedLocation(LatLng? value) {
    _selectedLocation = value;
    notifyListeners();
  }

  int? measurementUnit;
  int? farmTenure;

  DepartmentModel? _selectedDepartment;
  DepartmentModel? get selectedDepartment => _selectedDepartment;
  set selectedDepartment(DepartmentModel? value) {
    _selectedDepartment = value;
    notifyListeners();
  }

  LocationScreenStateEnum _status = LocationScreenStateEnum.idle;

  LocationScreenStateEnum get status => _status;

  bool get isLoading =>
      _status == LocationScreenStateEnum.loadingLocation ||
      _status == LocationScreenStateEnum.loadingInitialData;

  List<DepartmentModel> get filteredDepartments => _filteredDepartments;

  LatLng? get currentLocation => _currentLocation;

  Future<LatLng?> getUserLocation() async {
    _status = LocationScreenStateEnum.loadingLocation;
    notifyListeners();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _status = LocationScreenStateEnum.validateError;
        notifyListeners();
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _status = LocationScreenStateEnum.validateError;
          notifyListeners();
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _status = LocationScreenStateEnum.validateError;
        notifyListeners();
        return null;
      }

      Position position = await Geolocator.getCurrentPosition();

      _currentLocation = LatLng(position.latitude, position.longitude);
      _status = LocationScreenStateEnum.loaded;
      notifyListeners();

      return _currentLocation;
    } catch (error) {
      _status = LocationScreenStateEnum.error;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> fetchInitialData() async {
    _status = LocationScreenStateEnum.loadingInitialData;
    notifyListeners();

    try {
      _allDepartments = await departmentService.loadDepartments();
      _filteredDepartments = List.from(_allDepartments);
      _selectedDepartment = null;
      selectedLocation = null;
      _status = LocationScreenStateEnum.loaded;
    } catch (error) {
      _status = LocationScreenStateEnum.error;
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
}
