import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_classification_repository.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_classification_model.dart';

class ParasiteLivestockClassificationService {
  final ParasiteLivestockClassificationRepository parasiteLivestockClassificationRepository;

  ParasiteLivestockClassificationService({required this.parasiteLivestockClassificationRepository});

  Future<List<ParasiteLivestockClassificationModel>> loadParasiteLivestockClassifications() async {
    final entities = await parasiteLivestockClassificationRepository.getAll();

    return entities
        .map(
          (e) => ParasiteLivestockClassificationModel(
            parasiteLivestockClassificationId: e.parasiteLivestockClassificationId,
            name: e.name,
            status: e.status,
          ),
        )
        .toList();
  }
}
