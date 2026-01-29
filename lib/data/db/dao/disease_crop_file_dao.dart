import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/disease_crop_file_entity.dart';

@dao
abstract class DiseaseCropFileDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<DiseaseCropFileEntity> list);

  @Query('SELECT * FROM DiseaseCropFile')
  Future<List<DiseaseCropFileEntity>> getAll();

  @Query('DELETE FROM DiseaseCropFile')
  Future<void> clear();

  @transaction
  Future<void> syncDiseaseCropFile(List<DiseaseCropFileEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM DiseaseCropFile WHERE diseaseCropId = :diseaseCropId')
  Future<List<DiseaseCropFileEntity>> getAllByDiseaseCropId(int diseaseCropId);
}
