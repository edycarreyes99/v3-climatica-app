import 'package:v3_climatica_app/data/db/repositories/resilience_level_repository.dart';
import 'package:v3_climatica_app/domain/models/resilience_level_model.dart';

class ResilienceLevelService {
  final ResilienceLevelRepository resilienceLevelRepository;

  ResilienceLevelService({required this.resilienceLevelRepository});

  Future<List<ResilienceLevelModel>> loadResilienceLevels() async {
    final entities = await resilienceLevelRepository.getAll();
    return entities.map(_mapEntityToModel).toList();
  }

  Future<ResilienceLevelModel?> getResilienceLevelById(int id) async {
    final entity = await resilienceLevelRepository.getById(id);
    if (entity == null) return null;
    return _mapEntityToModel(entity);
  }

  ResilienceLevelModel _mapEntityToModel(dynamic e) {
    return ResilienceLevelModel(
      resilienceLevelId: e.resilienceLevelId,
      name: e.name,
      message: e.message,
      criteria: e.criteria,
      scoreMin: e.scoreMin,
      scoreMax: e.scoreMax,
      imageUrl: e.imageUrl,
    );
  }
}
