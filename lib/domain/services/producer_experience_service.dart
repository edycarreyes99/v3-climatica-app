import 'package:v3_climatica_app/data/db/repositories/producer_experience_repository.dart';
import 'package:v3_climatica_app/domain/models/producer_experience_model.dart';

class ProducerExperienceService {
  final ProducerExperienceRepository repository;

  ProducerExperienceService({required this.repository});

  Future<List<ProducerExperienceModel>> loadProducerExperiences() async {
    final entities = await repository.getAll();
    return entities
        .map(
          (e) => ProducerExperienceModel(
            producerExperienceId: e.producerExperienceId,
            name: e.name,
            description: e.description,
            status: e.status,
            sortOrder: e.sortOrder,
          ),
        )
        .toList();
  }

  Future<ProducerExperienceModel?> loadProducerExperienceById(int id) async {
    final e = await repository.getById(id);
    if (e == null) return null;
    return ProducerExperienceModel(
      producerExperienceId: e.producerExperienceId,
      name: e.name,
      description: e.description,
      status: e.status,
      sortOrder: e.sortOrder,
    );
  }
}
