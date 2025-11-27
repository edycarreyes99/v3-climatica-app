import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/core/enums/plot_measurement_unit_enum.dart';
import 'package:v3_climatica_app/core/enums/plot_tenure_enum.dart';
import 'package:v3_climatica_app/data/db/entities/plot_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/plot_repository.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/providers/department_provider.dart';
import 'package:v3_climatica_app/domain/providers/plot_provider.dart';
import 'package:v3_climatica_app/locator.dart';

class ChoosePlotLocationScreenProvider extends ChangeNotifier {
  bool _isLoadingLocation = false;
  bool _isLoadingDepartments = false;

  bool get isLoadingLocation => _isLoadingLocation;

  bool get isLoadingDepartments => _isLoadingDepartments;
  List<DepartmentModel> _allDepartments = [];
  List<DepartmentModel> _filteredDepartmentList = [];

  List<DepartmentModel> get filteredDepartmentList => _filteredDepartmentList;
  LatLng? _currentLocation;

  LatLng? get currentLocation => _currentLocation;
  PlotMeasurementUnitEnum plotMeasurementUnit = PlotMeasurementUnitEnum.hectare;
  PlotTenureEnum plotTenure = PlotTenureEnum.owned;
  final DepartmentProvider _departmentProvider = locator<DepartmentProvider>();
  final PlotProvider _plotProvider = locator<PlotProvider>();

  final TextEditingController plotNameController = TextEditingController();
  final TextEditingController plotPlantingAreaController =
      TextEditingController();

  Future<LatLng?> getUserLocation() async {
    _isLoadingLocation = true;
    notifyListeners();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _isLoadingLocation = false;
        notifyListeners();
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _isLoadingLocation = false;
          notifyListeners();
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _isLoadingLocation = false;
        notifyListeners();
        return null;
      }

      Position position = await Geolocator.getCurrentPosition();

      _currentLocation = LatLng(position.latitude, position.longitude);

      _isLoadingLocation = false;
      notifyListeners();

      return _currentLocation;
    } catch (error) {
      _isLoadingLocation = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> fetchDepartmentsData() async {
    _isLoadingDepartments = true;
    notifyListeners();

    try {
      await _departmentProvider.loadDepartment();
      _allDepartments = _departmentProvider.departmentList;
      _filteredDepartmentList = List.from(_allDepartments);
    } catch (error) {
      rethrow;
    } finally {
      _isLoadingDepartments = false;
      notifyListeners();
    }
  }

  void filterDepartments(String query) {
    if (query.isEmpty) {
      _filteredDepartmentList = List.from(_allDepartments);
    } else {
      _filteredDepartmentList = _allDepartments
          .where(
            (dept) => dept.name.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    }
    notifyListeners();
  }

  Future<int?> savePlot() {
    try {
      final plot = PlotEntity(
        lat: _currentLocation!.latitude,
        long: _currentLocation!.longitude,
        name: plotNameController.text,
        plantingArea: double.parse(plotPlantingAreaController.text),
        unitOfMeasurement: plotMeasurementUnit.value,
        tenure: plotTenure.value,
      );
      return _plotProvider.insertPlot(plot);
    } catch (e) {
      rethrow;
    }
  }
}
