import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/map_type_enum.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/domain/services/soil_descriptor_service.dart';
import 'package:v3_climatica_app/domain/services/map_classification_service.dart';
import 'package:v3_climatica_app/domain/models/map_classification_model.dart';
import 'package:v3_climatica_app/data/api/dtos/soil_descriptor/soil_descriptor_get_soil_description_response.dart';
import 'package:v3_climatica_app/data/api/controllers/location_controller.dart';
import 'package:v3_climatica_app/domain/services/soil_descriptor_location_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum SoilDetailStateEnum { idle, loading, loaded, processing, success, error }

class SoilDetailProvider extends ChangeNotifier {
  final _soilDescriptorService = locator<SoilDescriptorService>();
  final _mapClassificationService = locator<MapClassificationService>();
  final _locationController = locator<LocationController>();
  final _locationService = locator<SoilDescriptorLocationService>();

  SoilDetailStateEnum _status = SoilDetailStateEnum.idle;
  SoilDetailStateEnum get status => _status;

  bool _isFetching = false;
  int? _farmId;
  int? _locationId;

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
    _isFetching = false;
    _status = SoilDetailStateEnum.idle;
    notifyListeners();
  }

  String getMapTypeName(MapTypeEnum mapType, AppLocalizations l10n) {
    if (mapType.value == MapTypeEnum.depth.value) {
      return l10n.soilDescriptorMapTypeDepthLabel;
    } else if (mapType.value == MapTypeEnum.drainage.value) {
      return l10n.soilDescriptorMapTypeDrainageLabel;
    } else if (mapType.value == MapTypeEnum.erosion.value) {
      return l10n.soilDescriptorMapTypeErosionLabel;
    } else if (mapType.value == MapTypeEnum.stoniness.value) {
      return l10n.soilDescriptorMapTypeStoninessLabel;
    } else if (mapType.value == MapTypeEnum.soilTexture.value) {
      return l10n.soilDescriptorMapTypeSoilTextureLabel;
    } else if (mapType.value == MapTypeEnum.slope.value) {
      return l10n.soilDescriptorMapTypeSlopeLabel;
    } else if (mapType.value == MapTypeEnum.agriculturalVocation.value) {
      return l10n.soilDescriptorMapTypeAgriculturalVocationLabel;
    } else {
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
