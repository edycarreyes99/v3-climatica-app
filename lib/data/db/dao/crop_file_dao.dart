import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/crop_file_entity.dart';

@dao
abstract class CropFileDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<CropFileEntity> list);

  @Query('DELETE FROM CropFile')
  Future<void> clear();

  @transaction
  Future<void> syncCropFile(List<CropFileEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM CropFile')
  Future<List<CropFileEntity>> getAll();

  @Query('SELECT * FROM CropFile WHERE cropId = :cropId')
  Future<List<CropFileEntity>>  getAllByCropId(int cropId);
}
