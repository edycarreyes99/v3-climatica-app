import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_file_entity.dart';

@dao
abstract class DiseaseLivestockFileDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<DiseaseLivestockFileEntity> list);

  @Query('SELECT * FROM DiseaseLivestockFile')
  Future<List<DiseaseLivestockFileEntity>> getAll();

  @Query('SELECT * FROM DiseaseLivestockFile WHERE diseaseLivestockId = :diseaseLivestockId')
  Future<List<DiseaseLivestockFileEntity>> getByDiseaseLivestockId(int diseaseLivestockId);

  @Query('DELETE FROM DiseaseLivestockFile')
  Future<void> clear();

  @transaction
  Future<void> syncDiseaseLivestockFile(List<DiseaseLivestockFileEntity> list) async {
    await clear();
    await insertAll(list);
  }
}
