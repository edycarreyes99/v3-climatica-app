import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_transmission_entity.dart';

@dao
abstract class DiseaseLivestockTransmissionDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<DiseaseLivestockTransmissionEntity> list);

  @Query('SELECT * FROM DiseaseLivestockTransmission')
  Future<List<DiseaseLivestockTransmissionEntity>> getAll();

  @Query('SELECT * FROM DiseaseLivestockTransmission WHERE diseaseLivestockId = :diseaseLivestockId')
  Future<List<DiseaseLivestockTransmissionEntity>> getByDiseaseLivestockId(int diseaseLivestockId);

  @Query('DELETE FROM DiseaseLivestockTransmission')
  Future<void> clear();

  @transaction
  Future<void> syncDiseaseLivestockTransmission(
    List<DiseaseLivestockTransmissionEntity> list,
  ) async {
    await clear();
    await insertAll(list);
  }
}
