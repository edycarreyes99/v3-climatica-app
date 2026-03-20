import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/seed_category_entity.dart';

@dao
abstract class SeedCategoryDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<SeedCategoryEntity> items);

  @Query('SELECT * FROM SeedCategory')
  Future<List<SeedCategoryEntity>> getAll();

  @Query('DELETE FROM SeedCategory')
  Future<void> clear();

  @transaction
  Future<void> syncSeedCategory(List<SeedCategoryEntity> items) async {
    await clear();
    await insertAll(items);
  }
}
