import 'package:v3_climatica_app/data/db/entities/parasite_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_control_entity.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_damage_entity.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_control_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_damage_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_repository.dart';
import 'package:v3_climatica_app/domain/models/library_parasite_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_file_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_control_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_damage_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_model.dart';

class ParasiteLivestockService {
  final ParasiteFileRepository parasiteFileRepository;
  final ParasiteLivestockRepository parasiteLivestockRepository;
  final ParasiteLivestockControlRepository parasiteLivestockControlRepository;
  final ParasiteLivestockDamageRepository parasiteLivestockDamageRepository;

  ParasiteLivestockService({
    required this.parasiteFileRepository,
    required this.parasiteLivestockRepository,
    required this.parasiteLivestockControlRepository,
    required this.parasiteLivestockDamageRepository,
  });

  Future<LibraryParasiteLivestockModel> loadLibraryParasites() async {
    final results = await Future.wait([
      parasiteFileRepository.getAll(),
      parasiteLivestockControlRepository.getAll(),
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

      final parasiteLivestockControls = (results[1] as List<ParasiteLivestockControlEntity>)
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

      final parasiteLivestockDamages = (results[2] as List<ParasiteLivestockDamageEntity>)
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
        parasiteLivestockControls: parasiteLivestockControls,
        parasiteLivestockDamages: parasiteLivestockDamages,
      );
    } catch (_) {
      rethrow;
    }
  }

  Future<LibraryParasiteLivestockModel> loadLibraryParasite(int parasiteLivestockId) async {
    final results = await Future.wait([
      parasiteFileRepository.getAllByParasiteLivestockId(parasiteLivestockId),
      parasiteLivestockControlRepository.getAllByParasiteLivestockId(parasiteLivestockId),
      parasiteLivestockDamageRepository.getAllByParasiteLivestockId(parasiteLivestockId),
      parasiteLivestockRepository.getById(parasiteLivestockId),
    ]);

    final parasiteLivestockEntity = (results[3] as ParasiteLivestockEntity);

    final parasiteLivestockModel = ParasiteLivestockModel(
      parasiteLivestockId: parasiteLivestockEntity.parasiteLivestockId,
      name: parasiteLivestockEntity.name,
      parasiteLivestockClassificationId: parasiteLivestockEntity.parasiteLivestockClassificationId,
      scientificallyName: parasiteLivestockEntity.scientificallyName,
      status: parasiteLivestockEntity.status,
    );

    final parasiteFiles = (results[0] as List<ParasiteFileEntity>)
        .map(
          (pF) => ParasiteFileModel(
            fileId: pF.fileId,
            parasiteId: pF.parasiteId,
            imageUrl: pF.imageUrl,
          ),
        )
        .toList();

    final parasiteLivestockControls = (results[1] as List<ParasiteLivestockControlEntity>)
        .map(
          (pLC) => ParasiteLivestockControlModel(
            parasiteLivestockControl: pLC.parasiteLivestockControl,
            parasiteLivestockId: pLC.parasiteLivestockId,
            parasiteLivestockControlTypeId: pLC.parasiteLivestockControlTypeId,
            description: pLC.description,
            position: pLC.position,
          ),
        )
        .toList();

    final parasiteLivestockDamages = (results[2] as List<ParasiteLivestockDamageEntity>)
        .map(
          (pLD) => ParasiteLivestockDamageModel(
            parasiteLivestockDamageId: pLD.parasiteLivestockDamageId,
            parasiteLivestockId: pLD.parasiteLivestockId,
            description: pLD.description,
            position: pLD.position,
          ),
        )
        .toList();

    return LibraryParasiteLivestockModel(
      parasiteLivestock: parasiteLivestockModel,
      parasiteFiles: parasiteFiles,
      parasiteLivestockControls: parasiteLivestockControls,
      parasiteLivestockDamages: parasiteLivestockDamages,
    );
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
