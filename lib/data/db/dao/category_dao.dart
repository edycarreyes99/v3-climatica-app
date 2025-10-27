 
import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/category_entity.dart';

@dao
abstract class CategoryDao {
  @Query('SELECT * FROM Categories')
  Future<List<CategoryEntity>> getAll();

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<CategoryEntity> todos);

  @Query('DELETE FROM Categories')
  Future<void> clear();

  @transaction
  Future<void> replaceAll(List<CategoryEntity> categories) async {
    await clear();
    await insertAll(categories);
  }
}
