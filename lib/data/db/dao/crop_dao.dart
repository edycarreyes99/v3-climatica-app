import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/crop_entity.dart';

@dao
abstract class CropDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<CropEntity> list);

  /// Clears all stored crop data.
  @Query('DELETE FROM Crop')
  Future<void> clear();

  @transaction
  Future<void> syncCrop(List<CropEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM Crop ORDER BY id ASC')
  Future<List<CropEntity>> getAll();
}
