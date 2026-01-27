import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/disease_crop_entity.dart';

@dao
abstract class DiseaseCropDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<DiseaseCropEntity> list);

  @Query('SELECT * FROM DiseaseCrop')
  Future<List<DiseaseCropEntity>> getAll();

  @Query('DELETE FROM DiseaseCrop')
  Future<void> clear();

  @transaction
  Future<void> syncDiseaseCrop(List<DiseaseCropEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM DiseaseCrop WHERE diseaseCropId = :diseaseCropId')
  Future<DiseaseCropEntity?> getById(int diseaseCropId);
}
