import 'package:v3_climatica_app/data/db/repositories/disease_crop_repository.dart';
import 'package:v3_climatica_app/domain/models/disease_crop_model.dart';

class DiseaseCropService {
  final DiseaseCropRepository diseaseCropRepository;

  DiseaseCropService({required this.diseaseCropRepository});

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
}
