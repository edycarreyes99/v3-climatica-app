import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/providers/department_provider.dart';
import 'package:v3_climatica_app/locator.dart';

enum ChoosePlotLocationStatus {
  idle,
  loadingLocation,
  loadingDepartments,
  loaded,
  error,
}

class ChoosePlotLocationScreenProvider extends ChangeNotifier {
  ChoosePlotLocationStatus _status = ChoosePlotLocationStatus.idle;

  List<DepartmentModel> _allDepartments = [];
  List<DepartmentModel> _filteredDepartmentList = [];

  LatLng? _currentLocation;

  bool get isLoadingLocation =>
      _status == ChoosePlotLocationStatus.loadingLocation;

  bool get isLoadingDepartments =>
      _status == ChoosePlotLocationStatus.loadingDepartments;

  LatLng? get currentLocation => _currentLocation;

  List<DepartmentModel> get filteredDepartmentList => _filteredDepartmentList;

  DepartmentProvider departmentProvider = locator<DepartmentProvider>();

  Future<LatLng?> getUserLocation() async {
    _status = ChoosePlotLocationStatus.loadingLocation;
    notifyListeners();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _status = ChoosePlotLocationStatus.error;
        notifyListeners();
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _status = ChoosePlotLocationStatus.error;
          notifyListeners();
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _status = ChoosePlotLocationStatus.error;
        notifyListeners();
        return null;
      }

      Position position = await Geolocator.getCurrentPosition();

      _currentLocation = LatLng(position.latitude, position.longitude);
      _status = ChoosePlotLocationStatus.loaded;
      notifyListeners();

      return _currentLocation;

    } catch (error) {
      _status = ChoosePlotLocationStatus.error;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> fetchDepartmentsData() async {
    _status = ChoosePlotLocationStatus.loadingDepartments;
    notifyListeners();

    try {
      await departmentProvider.loadDepartment();
      _allDepartments = departmentProvider.departmentList;
      _filteredDepartmentList = List.from(_allDepartments);

      _status = ChoosePlotLocationStatus.loaded;
    } catch (error) {
      _status = ChoosePlotLocationStatus.error;
    }

    notifyListeners();
  }

  void filterDepartments(String query) {
    if (query.isEmpty) {
      _filteredDepartmentList = List.from(_allDepartments);
    } else {
      _filteredDepartmentList = _allDepartments
          .where((dept) => dept.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }
}