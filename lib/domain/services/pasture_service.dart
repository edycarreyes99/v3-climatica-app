import 'package:v3_climatica_app/data/db/entities/pasture_classification_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_cycle_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_manage_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_nutrition_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_pasture_use_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_use_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_classification_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_cycle_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_manage_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_manage_type_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_nutrition_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_pasture_use_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_use_repository.dart';
import 'package:v3_climatica_app/domain/models/library_pasture_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_classification_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_cycle_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_file_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_manage_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_nutrition_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_pasture_use_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_use_model.dart';

class PastureService {
  final PastureRepository pastureRepository;
  final PastureClassificationRepository pastureClassificationRepository;
  final PastureCycleRepository pastureCycleRepository;
  final PastureFileRepository pastureFileRepository;
  final PastureManageRepository pastureManageRepository;
  final PastureManageTypeRepository pastureManageTypeRepository;
  final PastureNutritionRepository pastureNutritionRepository;
  final PasturePastureUseRepository pasturePastureUseRepository;
  final PastureUseRepository pastureUseRepository;

  PastureService({
    required this.pastureRepository,
    required this.pastureClassificationRepository,
    required this.pastureCycleRepository,
    required this.pastureFileRepository,
    required this.pastureManageRepository,
    required this.pastureManageTypeRepository,
    required this.pastureNutritionRepository,
    required this.pasturePastureUseRepository,
    required this.pastureUseRepository,
  });

  /// Loads pasture data from the local database and maps it to domain models.
  Future<List<PastureModel>> loadPasture() async {
    final entities = await pastureRepository.getAll();

    return entities.map((e) {
      return PastureModel(
        pastureId: e.pastureId,
        name: e.name,
        iconUrl: e.iconUrl,
        status: e.status,
        thumbnail: e.thumbnail,
        scientificallyName: e.scientificallyName,
        code: e.code,
        minHarvestDay: e.minHarvestDay,
        maxHarvestDay: e.maxHarvestDay,
        minCarryingCapacity: e.minCarryingCapacity,
        maxCarryingCapacity: e.maxCarryingCapacity,
        minYield: e.minYield,
        maxYield: e.maxYield,
        minTemp: e.minTemp,
        maxTemp: e.maxTemp,
        minRh: e.minRh,
        maxRh: e.maxRh,
        minPrecip: e.minPrecip,
        maxPrecip: e.maxPrecip,
        minElev: e.minElev,
        maxElev: e.maxElev,
        pastureClassificationId: e.pastureClassificationId,
        pastureCycleId: e.pastureCycleId,
      );
    }).toList();
  }

  Future<List<PastureModel>> loadUserPasture(int userId) async {
    final entities = await pastureRepository.getPastureByUserId(userId);

    return entities.map((e) {
      return PastureModel(
        pastureId: e.pastureId,
        name: e.name,
        iconUrl: e.iconUrl,
        status: e.status,
        thumbnail: e.thumbnail,
        scientificallyName: e.scientificallyName,
        code: e.code,
        minHarvestDay: e.minHarvestDay,
        maxHarvestDay: e.maxHarvestDay,
        minCarryingCapacity: e.minCarryingCapacity,
        maxCarryingCapacity: e.maxCarryingCapacity,
        minYield: e.minYield,
        maxYield: e.maxYield,
        minTemp: e.minTemp,
        maxTemp: e.maxTemp,
        minRh: e.minRh,
        maxRh: e.maxRh,
        minPrecip: e.minPrecip,
        maxPrecip: e.maxPrecip,
        minElev: e.minElev,
        maxElev: e.maxElev,
        pastureClassificationId: e.pastureClassificationId,
        pastureCycleId: e.pastureCycleId,
      );
    }).toList();
  }

  Future<LibraryPastureModel> loadLibraryPasture(int pastureId) async {
    try {
      final results = await Future.wait([
        pastureFileRepository.getByPastureId(pastureId),
        pastureManageRepository.getByPastureId(pastureId),
        pastureNutritionRepository.getByPastureId(pastureId),
        pasturePastureUseRepository.getByPastureId(pastureId),
      ]);

      final pastureFiles = (results[0] as List<PastureFileEntity>)
          .map(
            (e) => PastureFileModel(pastureId: e.pastureId, fileId: e.fileId, imageUrl: e.imageUrl),
          )
          .toList();

      final pastureManages = (results[1] as List<PastureManageEntity>)
          .map(
            (e) => PastureManageModel(
              pastureManageId: e.pastureManageId,
              pastureId: e.pastureId,
              pastureTypeManageId: e.pastureTypeManageId,
              description: e.description,
              position: e.position,
            ),
          )
          .toList();

      final pastureNutrition = (results[2] as List<PastureNutritionEntity>)
          .map(
            (e) => PastureNutritionModel(
              pastureNutritionId: e.pastureNutritionId,
              pastureId: e.pastureId,
              description: e.description,
              min: e.min,
              max: e.max,
              position: e.position,
            ),
          )
          .toList();

      final pasturePastureUses = (results[3] as List<PasturePastureUseEntity>)
          .map((e) => PasturePastureUseModel(pastureId: e.pastureId, pastureUseId: e.pastureUseId))
          .toList();

      final List<int> pastureUsesIds = pasturePastureUses.map((e) => e.pastureUseId).toList();

      final List<PastureUseEntity> pastureUsesEntities = await pastureUseRepository.getByIds(
        pastureUsesIds,
      );

      final pastureUses = pastureUsesEntities.map(
        (pE) => PastureUseModel(pastureUseId: pE.pastureUseId, name: pE.name, status: pE.status),
      ).toList();

      final PastureEntity pastureEntity =
          await pastureRepository.getById(pastureId) as PastureEntity;

      final PastureModel pastureModel = PastureModel(
        pastureId: pastureEntity.pastureId,
        name: pastureEntity.name,
        scientificallyName: pastureEntity.scientificallyName,
        pastureClassificationId: pastureEntity.pastureClassificationId,
        pastureCycleId: pastureEntity.pastureCycleId,
        iconUrl: pastureEntity.iconUrl,
        minHarvestDay: pastureEntity.minHarvestDay,
        maxHarvestDay: pastureEntity.maxHarvestDay,
        minCarryingCapacity: pastureEntity.minCarryingCapacity,
        maxCarryingCapacity: pastureEntity.maxCarryingCapacity,
        minYield: pastureEntity.minYield,
        maxYield: pastureEntity.maxYield,
        minTemp: pastureEntity.minTemp,
        maxTemp: pastureEntity.maxTemp,
        minRh: pastureEntity.minRh,
        maxRh: pastureEntity.maxRh,
        minPrecip: pastureEntity.minPrecip,
        maxPrecip: pastureEntity.maxPrecip,
        minElev: pastureEntity.minElev,
        maxElev: pastureEntity.maxElev,
        status: pastureEntity.status,
      );

      final PastureCycleEntity pastureCycleEntity =
          await pastureCycleRepository.getById(pastureModel.pastureCycleId) as PastureCycleEntity;

      final PastureCycleModel pastureCycleModel = PastureCycleModel(
        pastureCycleId: pastureCycleEntity.pastureCycleId,
        name: pastureCycleEntity.name,
        status: pastureCycleEntity.status,
      );

      final PastureClassificationEntity pastureClassificationEntity =
          await pastureClassificationRepository.getById(pastureModel.pastureClassificationId)
              as PastureClassificationEntity;

      final PastureClassificationModel pastureClassificationModel = PastureClassificationModel(
        pastureClassificationId: pastureClassificationEntity.pastureClassificationId,
        name: pastureClassificationEntity.name,
        status: pastureClassificationEntity.status,
      );

      return LibraryPastureModel(
        pasture: pastureModel,
        pastureFiles: pastureFiles,
        pastureManages: pastureManages,
        pastureNutrition: pastureNutrition,
        pastureCycle: pastureCycleModel,
        pastureClassification: pastureClassificationModel,
        pastureUses: pastureUses
      );
    } catch (_) {
      rethrow;
    }
  }
}
