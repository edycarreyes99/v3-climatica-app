import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/entities/location_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/location_repository.dart';
import 'package:v3_climatica_app/domain/models/location_model.dart';
import 'package:v3_climatica_app/domain/models/location_selector_model.dart';

class LocationService extends ChangeNotifier {
  final LocationRepository _repository;

  LocationService(this._repository);

  Future<List<LocationModel>> getAllByUserId(int userId) async {
    final entities = await _repository.getAllByUserId(userId);
    return entities
        .map(
          (e) => LocationModel(
            locationId: e.locationId,
            name: e.name,
            latitude: e.latitude,
            longitude: e.longitude,
            plantingArea: e.plantingArea,
            measurementUnitId: e.measurementUnitId,
            departmentId: e.departmentId,
            countryId: e.countryId,
            userId: e.userId,
            uuid: e.uuid,
            status: e.status,
          ),
        )
        .toList();
  }

  Future<List<LocationSelectorModel>> loadSelectorLocations(int userId) async {
    final entities = await _repository.getSelectorLocations(userId);
    return entities
        .map(
          (e) => LocationSelectorModel(
            locationId: e.locationId,
            name: e.name,
            latitude: e.latitude,
            longitude: e.longitude,
            plantingArea: e.plantingArea,
            departmentName: e.departmentName,
            measurementUnitName: e.measurementUnitName,
          ),
        )
        .toList();
  }

  Future<LocationModel?> getByLatLang(double latitude, double longitude) async {
    final entity = await _repository.getByLatLang(latitude, longitude);
    if (entity == null) return null;
    return LocationModel(
      locationId: entity.locationId,
      name: entity.name,
      latitude: entity.latitude,
      longitude: entity.longitude,
      plantingArea: entity.plantingArea,
      measurementUnitId: entity.measurementUnitId,
      departmentId: entity.departmentId,
      countryId: entity.countryId,
      userId: entity.userId,
      uuid: entity.uuid,
      status: entity.status,
    );
  }

  Future<void> insert(LocationModel location) async {
    final entity = _mapToEntity(location);
    await _repository.insert(entity);
  }

  Future<LocationModel?> getById(int id) async {
    final entity = await _repository.getById(id);
    if (entity == null) return null;
    return LocationModel(
      locationId: entity.locationId,
      name: entity.name,
      latitude: entity.latitude,
      longitude: entity.longitude,
      plantingArea: entity.plantingArea,
      measurementUnitId: entity.measurementUnitId,
      departmentId: entity.departmentId,
      countryId: entity.countryId,
      userId: entity.userId,
      uuid: entity.uuid,
      status: entity.status,
    );
  }

  Future<void> delete(int locationId) async {
    await _repository.delete(locationId);
    notifyListeners();
  }

  LocationEntity _mapToEntity(LocationModel model) {
    return LocationEntity(
      locationId: model.locationId,
      name: model.name,
      latitude: model.latitude,
      longitude: model.longitude,
      plantingArea: model.plantingArea,
      measurementUnitId: model.measurementUnitId,
      departmentId: model.departmentId,
      countryId: model.countryId,
      userId: model.userId,
      uuid: model.uuid,
      status: model.status,
    );
  }
}
