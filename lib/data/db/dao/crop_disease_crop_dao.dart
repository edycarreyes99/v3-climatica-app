import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/crop_disease_crop_entity.dart';

@dao
abstract class CropDiseaseCropDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<CropDiseaseCropEntity> list);

  @Query('SELECT * FROM CropDiseaseCrop')
  Future<List<CropDiseaseCropEntity>> getAll();

  @Query('DELETE FROM CropDiseaseCrop')
  Future<void> clear();

  @transaction
  Future<void> syncCropDiseaseCrop(List<CropDiseaseCropEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM CropDiseaseCrop WHERE diseaseCropId = :diseaseCropId')
  Future<List<CropDiseaseCropEntity>> getAllByDiseaseCropId(int diseaseCropId);
}
