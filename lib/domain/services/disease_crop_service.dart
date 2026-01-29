import 'package:v3_climatica_app/data/db/entities/crop_disease_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_crop_file_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_disease_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_crop_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_crop_repository.dart';
import 'package:v3_climatica_app/domain/models/crop_disease_crop_model.dart';
import 'package:v3_climatica_app/domain/models/disease_crop_file_model.dart';
import 'package:v3_climatica_app/domain/models/disease_crop_model.dart';
import 'package:v3_climatica_app/domain/models/library_disease_crop_model.dart';

class DiseaseCropService {
  final DiseaseCropRepository diseaseCropRepository;
  final DiseaseCropFileRepository diseaseCropFileRepository;
  final CropDiseaseCropRepository cropDiseaseCropRepository;

  DiseaseCropService({
    required this.diseaseCropRepository,
    required this.diseaseCropFileRepository,
    required this.cropDiseaseCropRepository,
  });

  Future<List<DiseaseCropModel>> loadDiseaseCrops() async {
    try {
      final entities = await diseaseCropRepository.getAll();
      return entities.map((e) {
        return DiseaseCropModel(
          diseaseCropId: e.diseaseCropId,
          name: e.name,
          scientificallyName: e.scientificallyName,
          description: e.description,
          symptom: e.symptom,
          controlMeasure: e.controlMeasure,
          status: e.status,
          thumbnail: e.thumbnail,
        );
      }).toList();
    } catch (error) {
      rethrow;
    }
  }

  Future<DiseaseCropModel?> getById(int diseaseCropId) async {
    DiseaseCropEntity entity = (await diseaseCropRepository.getById(diseaseCropId))!;

    return DiseaseCropModel(
      diseaseCropId: entity.diseaseCropId,
      name: entity.name,
      scientificallyName: entity.scientificallyName,
      description: entity.description,
      symptom: entity.symptom,
      controlMeasure: entity.controlMeasure,
      status: entity.status,
      thumbnail: entity.thumbnail,
    );
  }

  Future<LibraryDiseaseCropModel> loadLibraryDiseaseCrop(int diseaseCropId) async {
    try {
      final results = await Future.wait([
        diseaseCropRepository.getById(diseaseCropId),
        diseaseCropFileRepository.getAllByDiseaseCropId(diseaseCropId),
        cropDiseaseCropRepository.getAllByDiseaseCropId(diseaseCropId),
      ]);

      final diseaseCropEntity = results[0] as DiseaseCropEntity;

      final diseaseCropModel = DiseaseCropModel(
        diseaseCropId: diseaseCropEntity.diseaseCropId,
        name: diseaseCropEntity.name,
        scientificallyName: diseaseCropEntity.scientificallyName,
        description: diseaseCropEntity.description,
        symptom: diseaseCropEntity.symptom,
        controlMeasure: diseaseCropEntity.controlMeasure,
        status: diseaseCropEntity.status,
        thumbnail: diseaseCropEntity.thumbnail,
      );

      final diseaseCropFiles = (results[1] as List<DiseaseCropFileEntity>)
          .map(
            (e) => DiseaseCropFileModel(
              diseaseCropId: e.diseaseCropId,
              fileId: e.fileId,
              imageUrl: e.imageUrl,
            ),
          )
          .toList();

      final cropDiseaseCrops = (results[2] as List<CropDiseaseCropEntity>)
          .map((e) => CropDiseaseCropModel(cropId: e.cropId, diseaseCropId: e.diseaseCropId))
          .toList();

      return LibraryDiseaseCropModel(
        diseaseCropModel: diseaseCropModel,
        diseaseCropFiles: diseaseCropFiles,
        cropDiseaseCrops: cropDiseaseCrops,
      );
    } catch (error) {
      rethrow;
    }
  }
}
