import 'package:v3_climatica_app/data/db/repositories/cultivation_frequency_repository.dart';
import 'package:v3_climatica_app/domain/models/cultivation_frequency_model.dart';

class CultivationFrequencyService {
  final CultivationFrequencyRepository repository;

  CultivationFrequencyService({required this.repository});

  Future<List<CultivationFrequencyModel>> getAll() async {
    final entities = await repository.getAll();
    return entities
        .map(
          (e) => CultivationFrequencyModel(
            cultivationFrequencyId: e.cultivationFrequencyId,
            name: e.name,
            description: e.description,
            status: e.status,
          ),
        )
        .toList();
  }
}
