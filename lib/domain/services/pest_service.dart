import 'package:v3_climatica_app/data/db/repositories/pest_repository.dart';
import 'package:v3_climatica_app/domain/models/pest_model.dart';

class PestService {
  final PestRepository pestRepository;

  PestService({required this.pestRepository});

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
}
