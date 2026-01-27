import 'package:v3_climatica_app/data/db/entities/livestock_birth_weight_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_characteristic_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_management_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_productivity_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_birth_weight_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_characteristic_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_characteristic_type_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_management_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_productivity_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_repository.dart';
import 'package:v3_climatica_app/domain/models/library_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_birth_weight_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_characteristic_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_file_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_management_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_productivity_model.dart';

class LivestockService {
  final LivestockRepository livestockRepository;
  final LivestockBirthWeightRepository livestockBirthWeightRepository;
  final LivestockCharacteristicRepository livestockCharacteristicRepository;
  final LivestockCharacteristicTypeRepository livestockCharacteristicTypeRepository;
  final LivestockFileRepository livestockFileRepository;
  final LivestockManagementRepository livestockManagementRepository;
  final LivestockProductivityRepository livestockProductivityRepository;

  LivestockService({
    required this.livestockRepository,
    required this.livestockBirthWeightRepository,
    required this.livestockCharacteristicRepository,
    required this.livestockCharacteristicTypeRepository,
    required this.livestockFileRepository,
    required this.livestockManagementRepository,
    required this.livestockProductivityRepository,
  });

  /// Loads livestock from the local database and converts to domain models.
  Future<List<LivestockModel>> loadLivestock() async {
    final entities = await livestockRepository.getAll();

    return entities.map((e) {
      return LivestockModel(
        livestockId: e.livestockId,
        name: e.name,
        iconUrl: e.iconUrl,
        status: e.status,
        purposeId: e.purposeId,
        climateDescription: e.climateDescription,
        code: e.code,
        thumbnail: e.thumbnail
      );
    }).toList();
  }

  Future<List<LivestockModel>> loadUserLivestock(int userId) async {
    final entities = await livestockRepository.getLivestockByUserId(userId);

    return entities.map((e) {
      return LivestockModel(
        livestockId: e.livestockId,
        name: e.name,
        iconUrl: e.iconUrl,
        status: e.status,
        purposeId: e.purposeId,
        climateDescription: e.climateDescription,
        code: e.code,
        thumbnail: e.thumbnail,
      );
    }).toList();
  }

  Future<LibraryLivestockModel> loadLibraryLivestock(int livestockId) async {
    try {
      final results = await Future.wait([
        livestockBirthWeightRepository.getAllByLivestockId(livestockId),
        livestockCharacteristicRepository.getAllByLivestockId(livestockId),
        livestockFileRepository.getAllByLivestockId(livestockId),
        livestockManagementRepository.getAllByLivestockId(livestockId),
        livestockProductivityRepository.getAllByLivestockId(livestockId),
      ]);

      final birthWeights = (results[0] as List<LivestockBirthWeightEntity>)
          .map(
            (e) => LivestockBirthWeightModel(
              livestockId: e.livestockId,
              genderId: e.genderId,
              min: e.min,
              max: e.max,
            ),
          )
          .toList();

      final livestockCharacteristics = (results[1] as List<LivestockCharacteristicEntity>)
          .map(
            (e) => LivestockCharacteristicModel(
              livestockCharacteristicId: e.livestockCharacteristicId,
              livestockId: e.livestockId,
              livestockCharacteristicTypeId: e.livestockCharacteristicTypeId,
              description: e.description,
              status: e.status,
            ),
          )
          .toList();

      final livestockFiles = (results[2] as List<LivestockFileEntity>)
          .map(
            (e) => LivestockFileModel(
              livestockId: e.livestockId,
              fileId: e.fileId,
              imageUrl: e.imageUrl,
            ),
          )
          .toList();

      final livestockManagements = (results[3] as List<LivestockManagementEntity>)
          .map(
            (e) => LivestockManagementModel(
              livestockManagementId: e.livestockManagementId,
              livestockId: e.livestockId,
              technologyLevelId: e.technologyLevelId,
              managementTypeId: e.managementTypeId,
              position: e.position,
              description: e.description,
            ),
          )
          .toList();

      final livestockProductivity = (results[4] as List<LivestockProductivityEntity>)
          .map(
            (e) => LivestockProductivityModel(
              livestockId: e.livestockId,
              purposeId: e.purposeId,
              measurementUnitId: e.measurementUnitId,
              genderId: e.genderId,
              min: e.min,
              max: e.max,
            ),
          )
          .toList();

      final List<LivestockModel> livestock = await loadLivestock();

      final LivestockModel livestockModel = livestock.firstWhere(
        (l) => l.livestockId == livestockId,
      );

      return LibraryLivestockModel(
        livestockModel: livestockModel,
        birthWeights: birthWeights,
        livestockCharacteristics: livestockCharacteristics,
        livestockFiles: livestockFiles,
        livestockManagements: livestockManagements,
        livestockProductivity: livestockProductivity,
      );
    } catch (_) {
      rethrow;
    }
  }
}
