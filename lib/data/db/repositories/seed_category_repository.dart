import 'package:v3_climatica_app/data/db/dao/seed_category_dao.dart';
import 'package:v3_climatica_app/data/db/entities/seed_category_entity.dart';

class SeedCategoryRepository {
  final SeedCategoryDao _dao;

  SeedCategoryRepository(this._dao);

  Future<List<SeedCategoryEntity>> getAll() => _dao.getAll();

  Future<SeedCategoryEntity?> getById(int id) => _dao.getById(id);

  Future<void> syncSeedCategory(List<SeedCategoryEntity> items) =>
      _dao.syncSeedCategory(items);
}
