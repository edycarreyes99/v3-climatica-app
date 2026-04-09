import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/enum/map_type_enum.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/domain/services/soil_descriptor_service.dart';
import 'package:v3_climatica_app/domain/services/map_classification_service.dart';
import 'package:v3_climatica_app/domain/models/map_classification_model.dart';
import 'package:v3_climatica_app/data/api/dtos/soil_descriptor/soil_descriptor_get_soil_description_response.dart';
import 'package:v3_climatica_app/data/api/controllers/location_controller.dart';
import 'package:v3_climatica_app/domain/services/location_service.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/core/providers/location_provider.dart';
import 'package:v3_climatica_app/locator.dart';

enum SoilDetailStateEnum { idle, loading, loaded, processing, success, error }

class SoilDetailProvider extends ChangeNotifier {
  final _soilDescriptorService = locator<SoilDescriptorService>();
  final _mapClassificationService = locator<MapClassificationService>();
  final _locationController = locator<LocationController>();
  final _locationService = locator<LocationService>();

  SoilDetailStateEnum _status = SoilDetailStateEnum.idle;
  SoilDetailStateEnum get status => _status;

  bool _isFetching = false;
  int? _farmId;
  int? _locationId;

  String? _name;
  double? _latitude;
  double? _longitude;
  bool _isFarm = false;

  String? get name => _name;
  double? get latitude => _latitude;
  double? get longitude => _longitude;
  bool get isFarm => _isFarm;

  List<SoilDescriptorResult> _soilResults = [];
  List<SoilDescriptorResult> get soilResults => _soilResults;

  List<MapClassificationModel> _classifications = [];
  List<MapClassificationModel> get classifications => _classifications;

  Future<void> fetchInitialData({
    int? farmId,
    int? locationId,
    bool showLoading = true,
  }) async {
    if (_farmId == farmId &&
        _locationId == locationId &&
        (farmId != null || locationId != null)) {
      return;
    }
    if (_isFetching) return;
    _isFetching = true;

    if (showLoading) {
      _status = SoilDetailStateEnum.loading;
      notifyListeners();
    }

    _farmId = farmId;
    _locationId = locationId;
    _soilResults = [];

    if (farmId != null) {
      final farm = locator<FarmProvider>().farms.firstWhereOrNull(
        (f) => f.farmId == farmId,
      );
      if (farm != null) {
        _name = farm.name;
        _latitude = farm.latitude;
        _longitude = farm.longitude;
        _isFarm = true;
      }
    } else if (locationId != null) {
      final location = locator<LocationProvider>().locations
          .firstWhereOrNull((l) => l.locationId == locationId);

      if (location == null) {
        final entity = await _locationService.getById(locationId);
        if (entity != null) {
          _name = entity.name;
          _latitude = entity.latitude;
          _longitude = entity.longitude;
        }
      } else {
        _name = location.name;
        _latitude = location.latitude;
        _longitude = location.longitude;
      }
      _isFarm = false;
    }

    try {
      final futures = await Future.wait([
        _soilDescriptorService.getSoilDescription(
          farmId: farmId,
          locationId: locationId,
        ),
        _mapClassificationService.getAll(),
      ]);

      final response = futures[0] as SoilDescriptorGetSoilDescriptionResponse;
      _classifications = futures[1] as List<MapClassificationModel>;

      _soilResults = response.data ?? [];

      _status = SoilDetailStateEnum.loaded;
    } catch (e) {
      _status = SoilDetailStateEnum.error;
    } finally {
      _isFetching = false;
      notifyListeners();
    }
  }

  void reset() {
    _soilResults = [];
    _classifications = [];
    _farmId = null;
    _locationId = null;
    _name = null;
    _latitude = null;
    _longitude = null;
    _isFarm = false;
    _isFetching = false;
    _status = SoilDetailStateEnum.idle;
    notifyListeners();
  }

  String getMapTypeName(MapTypeEnum mapType, AppLocalizations l10n) {
    switch (mapType) {
      case MapTypeEnum.depth:
        return l10n.soilDescriptorMapTypeDepthLabel;
      case MapTypeEnum.drainage:
        return l10n.soilDescriptorMapTypeDrainageLabel;
      case MapTypeEnum.erosion:
        return l10n.soilDescriptorMapTypeErosionLabel;
      case MapTypeEnum.stoniness:
        return l10n.soilDescriptorMapTypeStoninessLabel;
      case MapTypeEnum.soilTexture:
        return l10n.soilDescriptorMapTypeSoilTextureLabel;
      case MapTypeEnum.slope:
        return l10n.soilDescriptorMapTypeSlopeLabel;
      case MapTypeEnum.agriculturalVocation:
        return l10n.soilDescriptorMapTypeAgriculturalVocationLabel;
      default:
        return l10n.soilDescriptorMapTypeDepthLabel;
    }
  }

  String getMapTypeValueText(int mapTypeValue, AppLocalizations l10n) {
    final result = _soilResults.firstWhereOrNull(
      (e) => e.mapTypeId == mapTypeValue,
    );

    if (result == null) return "N/A";

    final classification = _classifications.firstWhereOrNull(
      (e) =>
          e.homologation == result.classificationMapId &&
          e.mapTypeId == mapTypeValue,
    );
    return classification?.description ?? "N/A";
  }

  Future<bool> deleteLocation(int locationId) async {
    try {
      _status = SoilDetailStateEnum.processing;
      notifyListeners();

      await _locationController.delete(locationId);
      await _locationService.delete(locationId);
      await locator<LocationProvider>().reloadLocations();

      _status = SoilDetailStateEnum.success;
      notifyListeners();
      return true;
    } catch (e) {
      _status = SoilDetailStateEnum.error;
      notifyListeners();
      return false;
    }
  }
}
