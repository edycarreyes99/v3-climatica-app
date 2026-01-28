import 'package:v3_climatica_app/data/db/entities/pest_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pest_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pest_file_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/pest_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pest_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pest_repository.dart';
import 'package:v3_climatica_app/domain/models/library_pest_model.dart';
import 'package:v3_climatica_app/domain/models/pest_crop_model.dart';
import 'package:v3_climatica_app/domain/models/pest_file_model.dart';
import 'package:v3_climatica_app/domain/models/pest_file_model.dart';
import 'package:v3_climatica_app/domain/models/pest_model.dart';

class PestService {
  final PestRepository pestRepository;
  final PestFileRepository pestFileRepository;
  final PestCropRepository pestCropRepository;

  PestService({
    required this.pestRepository,
    required this.pestFileRepository,
    required this.pestCropRepository,
  });

  Future<List<PestModel>> loadPests() async {
    try {
      final entities = await pestRepository.getAll();
      return entities.map((e) {
        return PestModel(
          pestId: e.pestId,
          name: e.name,
          scientificallyName: e.scientificallyName,
          description: e.description,
          damageCause: e.damageCause,
          controlMeasures: e.controlMeasures,
          status: e.status,
          thumbnail: e.thumbnail,
        );
      }).toList();
    } catch (error) {
      rethrow;
    }
  }

  Future<PestModel> getById(int pestId) async {
    try {
      final entity = (await pestRepository.getById(pestId) as PestEntity);
      return PestModel(
        pestId: entity.pestId,
        name: entity.name,
        scientificallyName: entity.scientificallyName,
        description: entity.description,
        damageCause: entity.damageCause,
        controlMeasures: entity.controlMeasures,
        status: entity.status,
        thumbnail: entity.thumbnail,
      );
    } catch (error) {
      rethrow;
    }
  }

  Future<LibraryPestModel> loadLibraryPest(int pestId) async {
    try {
      final results = await Future.wait([
        pestRepository.getById(pestId), // 0
        pestFileRepository.getAllByPestId(pestId), // 1
        pestCropRepository.getAllByPestId(pestId), // 2
      ]);

      final pestEntity = results[0] as PestEntity;
      final pestModel = PestModel(
        pestId: pestEntity.pestId,
        name: pestEntity.name,
        scientificallyName: pestEntity.scientificallyName,
        description: pestEntity.description,
        damageCause: pestEntity.damageCause,
        controlMeasures: pestEntity.controlMeasures,
        status: pestEntity.status,
      );

      final pestFiles = (results[1] as List<PestFileEntity>)
          .map((e) => PestFileModel(pestId: pestId, fileId: e.fileId, imageUrl: e.imageUrl))
          .toList();

      final pestCrops = (results[2] as List<PestCropEntity>)
          .map((e) => PestCropModel(pestId: e.pestId, cropId: e.cropId))
          .toList();

      return LibraryPestModel(pestModel: pestModel, pestFiles: pestFiles, pestCrops: pestCrops);
    } catch (error) {
      rethrow;
    }
  }
}
