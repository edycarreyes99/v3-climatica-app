import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_symptom_entity.dart';

@dao
abstract class DiseaseLivestockSymptomDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<DiseaseLivestockSymptomEntity> list);

  @Query('SELECT * FROM DiseaseLivestockSymptom')
  Future<List<DiseaseLivestockSymptomEntity>> getAll();

  @Query('DELETE FROM DiseaseLivestockSymptom')
  Future<void> clear();

  @transaction
  Future<void> syncDiseaseLivestockSymptom(List<DiseaseLivestockSymptomEntity> list) async {
    await clear();
    await insertAll(list);
  }
}
