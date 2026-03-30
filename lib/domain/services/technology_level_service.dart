import 'package:v3_climatica_app/data/db/repositories/technology_level_repository.dart';
import 'package:v3_climatica_app/domain/models/technology_level_model.dart';

class TechnologyLevelService {
  final TechnologyLevelRepository technologyLevelRepository;

  TechnologyLevelService({required this.technologyLevelRepository});

  Future<List<TechnologyLevelModel>> loadTechnologyLevels() async {
    final entities = await technologyLevelRepository.getAll();
    return entities
        .map(
          (e) => TechnologyLevelModel(
            technologyLevelId: e.technologyLevelId,
            name: e.name,
            status: e.status,
          ),
        )
        .toList();
  }

  Future<TechnologyLevelModel?> loadTechnologyLevelById(int id) async {
    final e = await technologyLevelRepository.getById(id);
    if (e == null) return null;
    return TechnologyLevelModel(
      technologyLevelId: e.technologyLevelId,
      name: e.name,
      status: e.status,
    );
  }
}
