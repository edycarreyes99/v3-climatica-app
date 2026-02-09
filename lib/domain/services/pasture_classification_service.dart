import 'package:v3_climatica_app/data/db/repositories/pasture_classification_repository.dart';
import 'package:v3_climatica_app/domain/models/pasture_classification_model.dart';

class PastureClassificationService {
  final PastureClassificationRepository pastureClassificationRepository;

  PastureClassificationService({required this.pastureClassificationRepository});

  Future<List<PastureClassificationModel>> loadPastureClassifications() async {
    final entities = await pastureClassificationRepository.getAll();

    return entities
        .map(
          (e) => PastureClassificationModel(
            pastureClassificationId: e.pastureClassificationId,
            name: e.name,
            status: e.status,
          ),
        )
        .toList();
  }
}
