import 'package:v3_climatica_app/data/db/repositories/seed_category_repository.dart';
import 'package:v3_climatica_app/domain/models/seed_category_model.dart';

class SeedCategoryService {
  final SeedCategoryRepository repository;

  SeedCategoryService({required this.repository});

  Future<List<SeedCategoryModel>> loadSeedCategories() async {
    final entities = await repository.getAll();
    return entities
        .map(
          (e) => SeedCategoryModel(
            seedCategoryId: e.seedCategoryId,
            name: e.name,
            description: e.description,
            status: e.status,
            sortOrder: e.sortOrder,
          ),
        )
        .toList();
  }

  Future<SeedCategoryModel?> loadSeedCategoryById(int id) async {
    final e = await repository.getById(id);
    if (e == null) return null;
    return SeedCategoryModel(
      seedCategoryId: e.seedCategoryId,
      name: e.name,
      description: e.description,
      status: e.status,
      sortOrder: e.sortOrder,
    );
  }
}
