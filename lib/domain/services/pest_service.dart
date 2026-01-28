import 'package:v3_climatica_app/data/db/entities/pest_entity.dart';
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
}
