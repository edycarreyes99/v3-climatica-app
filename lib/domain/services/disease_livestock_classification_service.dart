import 'package:v3_climatica_app/data/db/repositories/disease_livestock_classification_repository.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_classification_model.dart';

class DiseaseLivestockClassificationService {
  final DiseaseLivestockClassificationRepository diseaseLivestockClassificationRepository;

  DiseaseLivestockClassificationService({required this.diseaseLivestockClassificationRepository});

  Future<List<DiseaseLivestockClassificationModel>> loadDiseaseLivestockClassifications() async {
    final entities = await diseaseLivestockClassificationRepository.getAll();
    return entities
        .map(
          (dLC) => DiseaseLivestockClassificationModel(
            diseaseLivestockClassificationId: dLC.diseaseLivestockClassificationId,
            name: dLC.name,
            status: dLC.status,
          ),
        )
        .toList();
  }
}
