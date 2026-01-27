import 'package:v3_climatica_app/data/db/entities/parasite_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_classification_entity.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_control_entity.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_control_type_entity.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_damage_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_classification_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_control_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_control_type_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_damage_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_repository.dart';
import 'package:v3_climatica_app/domain/models/library_parasite_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_file_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_classification_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_control_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_control_type_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_damage_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_model.dart';

class ParasiteLivestockService {
  final ParasiteFileRepository parasiteFileRepository;
  final ParasiteLivestockRepository parasiteLivestockRepository;
  final ParasiteLivestockClassificationRepository parasiteLivestockClassificationRepository;
  final ParasiteLivestockControlRepository parasiteLivestockControlRepository;
  final ParasiteLivestockControlTypeRepository parasiteLivestockControlTypeRepository;
  final ParasiteLivestockDamageRepository parasiteLivestockDamageRepository;

  ParasiteLivestockService({
    required this.parasiteFileRepository,
    required this.parasiteLivestockRepository,
    required this.parasiteLivestockClassificationRepository,
    required this.parasiteLivestockControlRepository,
    required this.parasiteLivestockControlTypeRepository,
    required this.parasiteLivestockDamageRepository,
  });

  Future<LibraryParasiteLivestockModel> loadLibraryParasites() async {
    final results = await Future.wait([
      parasiteFileRepository.getAll(),
      parasiteLivestockClassificationRepository.getAll(),
      parasiteLivestockControlRepository.getAll(),
      parasiteLivestockControlTypeRepository.getAll(),
      parasiteLivestockDamageRepository.getAll(),
    ]);

    try {
      final parasiteFiles = (results[0] as List<ParasiteFileEntity>)
          .map(
            (pFE) => ParasiteFileModel(
              fileId: pFE.fileId,
              parasiteId: pFE.parasiteId,
              imageUrl: pFE.imageUrl,
            ),
          )
          .toList();

      final parasiteLivestockClassifications =
          (results[1] as List<ParasiteLivestockClassificationEntity>)
              .map(
                (pLCE) => ParasiteLivestockClassificationModel(
                  parasiteLivestockClassificationId: pLCE.parasiteLivestockClassificationId,
                  name: pLCE.name,
                  status: pLCE.status,
                ),
              )
              .toList();

      final parasiteLivestockControls = (results[2] as List<ParasiteLivestockControlEntity>)
          .map(
            (pLCE) => ParasiteLivestockControlModel(
              parasiteLivestockControl: pLCE.parasiteLivestockControl,
              parasiteLivestockId: pLCE.parasiteLivestockId,
              parasiteLivestockControlTypeId: pLCE.parasiteLivestockControlTypeId,
              description: pLCE.description,
              position: pLCE.position,
            ),
          )
          .toList();

      final parasiteLivestockControlTypes = (results[3] as List<ParasiteLivestockControlTypeEntity>)
          .map(
            (pLCTE) => ParasiteLivestockControlTypeModel(
              parasiteLivestockControlTypeId: pLCTE.parasiteLivestockControlTypeId,
              name: pLCTE.name,
              status: pLCTE.status,
            ),
          )
          .toList();

      final parasiteLivestockDamages = (results[4] as List<ParasiteLivestockDamageEntity>)
          .map(
            (pLDE) => ParasiteLivestockDamageModel(
              parasiteLivestockDamageId: pLDE.parasiteLivestockDamageId,
              parasiteLivestockId: pLDE.parasiteLivestockId,
              description: pLDE.description,
              position: pLDE.position,
            ),
          )
          .toList();

      return LibraryParasiteLivestockModel(
        parasiteFiles: parasiteFiles,
        parasiteLivestockClassifications: parasiteLivestockClassifications,
        parasiteLivestockControls: parasiteLivestockControls,
        parasiteLivestockControlTypes: parasiteLivestockControlTypes,
        parasiteLivestockDamages: parasiteLivestockDamages,
      );
    } catch (_) {
      rethrow;
    }
  }

  Future<List<ParasiteLivestockModel>> loadParasiteLivestock() async {
    final entities = await parasiteLivestockRepository.getAll();

    return entities
        .map(
          (e) => ParasiteLivestockModel(
            parasiteLivestockId: e.parasiteLivestockId,
            name: e.name,
            scientificallyName: e.scientificallyName,
            status: e.status,
            parasiteLivestockClassificationId: e.parasiteLivestockClassificationId,
            thumbnail: e.thumbnail,
          ),
        )
        .toList();
  }
}
