import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum MapScreenStateEnum {
  idle,
  loadingLocation,
  loadingInitialData,
  loaded,
  validateError,
  error,
}

class MapProvider extends ChangeNotifier {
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


  DepartmentModel? _selectedDepartment;
  DepartmentModel? get selectedDepartment => _selectedDepartment;
  set selectedDepartment(DepartmentModel? value) {
    _selectedDepartment = value;
    notifyListeners();
  }

  MapScreenStateEnum _status = MapScreenStateEnum.idle;

  MapScreenStateEnum get status => _status;

  bool get isLoading =>
      _status == MapScreenStateEnum.loadingLocation ||
      _status == MapScreenStateEnum.loadingInitialData;

  List<DepartmentModel> get filteredDepartments => _filteredDepartments;

  LatLng? get currentLocation => _currentLocation;

  Future<LatLng?> getUserLocation() async {
    _status = MapScreenStateEnum.loadingLocation;
    notifyListeners();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _status = MapScreenStateEnum.validateError;
        notifyListeners();
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _status = MapScreenStateEnum.validateError;
          notifyListeners();
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _status = MapScreenStateEnum.validateError;
        notifyListeners();
        return null;
      }

      Position position = await Geolocator.getCurrentPosition();

      _currentLocation = LatLng(position.latitude, position.longitude);
      _status = MapScreenStateEnum.loaded;
      notifyListeners();

      return _currentLocation;
    } catch (error) {
      _status = MapScreenStateEnum.error;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> fetchInitialData() async {
    _status = MapScreenStateEnum.loadingInitialData;
    notifyListeners();

    try {
      _allDepartments = await departmentService.loadDepartments();
      _filteredDepartments = List.from(_allDepartments);
      _selectedDepartment = null;
      selectedLocation = null;
      _status = MapScreenStateEnum.loaded;
    } catch (error) {
      _status = MapScreenStateEnum.error;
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
