import 'package:v3_climatica_app/data/db/entities/crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/crop_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/crop_practice_entity.dart';
import 'package:v3_climatica_app/data/db/entities/crop_variety_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_practice_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_variety_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_crop_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/crop_file_model.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/crop_practice_model.dart';
import 'package:v3_climatica_app/domain/models/crop_variety_model.dart';
import 'package:v3_climatica_app/domain/models/library_crop_model.dart';

class CropService {
  final CropRepository cropRepository;
  final FarmCropRepository farmCropRepository;
  final CropFileRepository cropFileRepository;
  final CropPracticeRepository cropPracticeRepository;
  final CropVarietyRepository cropVarietyRepository;
  final AuthPreferences authPreferences;

  CropService({
    required this.cropRepository,
    required this.farmCropRepository,
    required this.cropFileRepository,
    required this.cropPracticeRepository,
    required this.cropVarietyRepository,
    required this.authPreferences,
  });

  /// Loads crops from the local database and converts to domain models.
  Future<List<CropModel>> loadCrop() async {
    final entities = await cropRepository.getAll();

    return entities.map((e) {
      return CropModel(
        cropId: e.cropId,
        name: e.name,
        homologation: e.homologation,
        iconUrl: e.iconUrl,
        status: e.status,
        scientificallyName: e.scientificallyName,
        minTemp: e.minTemp,
        maxTemp: e.maxTemp,
        minRh: e.minRh,
        maxRh: e.maxRh,
        minPrecipitation: e.minPrecipitation,
        maxPrecipitation: e.maxPrecipitation,
        minElevation: e.minElevation,
        maxElevation: e.maxElevation,
        minSlope: e.minSlope,
        maxSlope: e.maxSlope,
        minSoilDepth: e.minSoilDepth,
        cultivationFrequencyId: e.cultivationFrequencyId,
      );
    }).toList();
  }

  Future<List<CropModel>> loadUserCrop(int userId) async {
    final entities = await cropRepository.getCropByUserId(userId);

    return entities.map((e) {
      return CropModel(
        cropId: e.cropId,
        name: e.name,
        homologation: e.homologation,
        scientificallyName: e.scientificallyName,
        minTemp: e.minTemp,
        maxTemp: e.maxTemp,
        minRh: e.minRh,
        maxRh: e.maxRh,
        minPrecipitation: e.minPrecipitation,
        maxPrecipitation: e.maxPrecipitation,
        minElevation: e.minElevation,
        maxElevation: e.maxElevation,
        minSlope: e.minSlope,
        maxSlope: e.maxSlope,
        minSoilDepth: e.minSoilDepth,
        iconUrl: e.iconUrl,
        status: e.status,
        cultivationFrequencyId: e.cultivationFrequencyId,
      );
    }).toList();
  }

  Future<List<CropModel>> loadCropMarketPrice() async {
    final entities = await cropRepository.getAllMarketPrice();

    return entities.map((e) {
      return CropModel(
        cropId: e.cropId,
        name: e.name,
        homologation: e.homologation,
        iconUrl: e.iconUrl,
        status: e.status,
        scientificallyName: e.scientificallyName,
        minTemp: e.minTemp,
        maxTemp: e.maxTemp,
        minRh: e.minRh,
        maxRh: e.maxRh,
        minPrecipitation: e.minPrecipitation,
        maxPrecipitation: e.maxPrecipitation,
        minElevation: e.minElevation,
        maxElevation: e.maxElevation,
        minSlope: e.minSlope,
        maxSlope: e.maxSlope,
        minSoilDepth: e.minSoilDepth,
        cultivationFrequencyId: e.cultivationFrequencyId,
      );
    }).toList();
  }

  Future<LibraryCropModel> loadLibraryCrop(int cropId) async {
    try {
      final results = await Future.wait([
        cropRepository.getById(cropId),
        cropFileRepository.getAllByCropId(cropId),
        cropPracticeRepository.getAllByCropId(cropId),
        cropVarietyRepository.getAllByCropId(cropId),
      ]);

      final cropEntity = (results[0] as CropEntity);

      final crop = CropModel(
        cropId: cropEntity.cropId,
        name: cropEntity.name,
        iconUrl: cropEntity.iconUrl,
        homologation: cropEntity.homologation,
        status: cropEntity.status,
        scientificallyName: cropEntity.scientificallyName,
        minTemp: cropEntity.minTemp,
        maxTemp: cropEntity.maxTemp,
        minRh: cropEntity.minRh,
        maxRh: cropEntity.maxRh,
        minPrecipitation: cropEntity.minPrecipitation,
        maxPrecipitation: cropEntity.maxPrecipitation,
        minElevation: cropEntity.minElevation,
        maxElevation: cropEntity.maxElevation,
        minSlope: cropEntity.minSlope,
        maxSlope: cropEntity.maxSlope,
        minSoilDepth: cropEntity.minSoilDepth,
        cultivationFrequencyId: cropEntity.cultivationFrequencyId,
      );

      final cropFiles = (results[1] as List<CropFileEntity>)
          .map(
            (e) => CropFileModel(
              cropId: e.cropId,
              fileId: e.fileId,
              imageUrl: e.imageUrl,
            ),
          )
          .toList();

      final cropPractices = (results[2] as List<CropPracticeEntity>)
          .map(
            (e) => CropPracticeModel(
              cropPracticeId: e.cropPracticeId,
              cropId: e.cropId,
              stageId: e.stageId,
              position: e.position,
              description: e.description,
            ),
          )
          .toList();

      final cropVarieties = (results[3] as List<CropVarietyEntity>)
          .map(
            (e) => CropVarietyModel(
              cropVarietyId: e.cropVarietyId,
              cropId: e.cropId,
              name: e.name,
              status: e.status,
            ),
          )
          .toList();

      return LibraryCropModel(
        crop: crop,
        cropFiles: cropFiles,
        cropPractices: cropPractices,
        cropVarieties: cropVarieties,
      );
    } catch (_) {
      rethrow;
    }
  }

  Future<List<CropModel>> getAllByIds(List<int> ids) async {
    final entities = await cropRepository.getAllByIds(ids);

    return entities.map((e) {
      return CropModel(
        cropId: e.cropId,
        name: e.name,
        iconUrl: e.iconUrl,
        status: e.status,
        scientificallyName: e.scientificallyName,
        minTemp: e.minTemp,
        maxTemp: e.maxTemp,
        minRh: e.minRh,
        maxRh: e.maxRh,
        minPrecipitation: e.minPrecipitation,
        maxPrecipitation: e.maxPrecipitation,
        minElevation: e.minElevation,
        maxElevation: e.maxElevation,
        minSlope: e.minSlope,
        maxSlope: e.maxSlope,
        minSoilDepth: e.minSoilDepth,
        homologation: e.homologation,
        cultivationFrequencyId: e.cultivationFrequencyId,
      );
    }).toList();
  }

  Future<List<CropModel>> loadPlantedCrops() async {
    final userId = authPreferences.getUserId();

    final entities = await cropRepository.getAllPlantedCrop(userId);

    return entities.map((e) {
      return CropModel(
        cropId: e.cropId,
        name: e.name,
        homologation: e.homologation,
        iconUrl: e.iconUrl,
        status: e.status,
        scientificallyName: e.scientificallyName,
        minTemp: e.minTemp,
        maxTemp: e.maxTemp,
        minRh: e.minRh,
        maxRh: e.maxRh,
        minPrecipitation: e.minPrecipitation,
        maxPrecipitation: e.maxPrecipitation,
        minElevation: e.minElevation,
        maxElevation: e.maxElevation,
        minSlope: e.minSlope,
        maxSlope: e.maxSlope,
        minSoilDepth: e.minSoilDepth,
        cultivationFrequencyId: e.cultivationFrequencyId,
      );
    }).toList();
  }

  Future<List<CropModel>> loadPlantedCropsByFarm(int farmId) async {
    final entities = await farmCropRepository.getFarmCropByFarmId(farmId);

    return entities.map((e) {
      return CropModel(
        cropId: e.cropId,
        name: e.name,
        homologation: e.homologation,
        iconUrl: e.iconUrl,
        status: e.status,
        scientificallyName: e.scientificallyName,
        minTemp: e.minTemp,
        maxTemp: e.maxTemp,
        minRh: e.minRh,
        maxRh: e.maxRh,
        minPrecipitation: e.minPrecipitation,
        maxPrecipitation: e.maxPrecipitation,
        minElevation: e.minElevation,
        maxElevation: e.maxElevation,
        minSlope: e.minSlope,
        maxSlope: e.maxSlope,
        minSoilDepth: e.minSoilDepth,
        cultivationFrequencyId: e.cultivationFrequencyId,
      );
    }).toList();
  }

  Future<CropModel?> getCropById(int id) async {
    final e = await cropRepository.getById(id);
    if (e == null) return null;
    return CropModel(
      cropId: e.cropId,
      name: e.name,
      homologation: e.homologation,
      iconUrl: e.iconUrl,
      status: e.status,
      scientificallyName: e.scientificallyName,
      minTemp: e.minTemp,
      maxTemp: e.maxTemp,
      minRh: e.minRh,
      maxRh: e.maxRh,
      minPrecipitation: e.minPrecipitation,
      maxPrecipitation: e.maxPrecipitation,
      minElevation: e.minElevation,
      maxElevation: e.maxElevation,
      minSlope: e.minSlope,
      maxSlope: e.maxSlope,
      minSoilDepth: e.minSoilDepth,
      cultivationFrequencyId: e.cultivationFrequencyId,
    );
  }
}
