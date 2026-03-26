import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/producer_experience_entity.dart';

@dao
abstract class ProducerExperienceDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<ProducerExperienceEntity> items);

  @Query('SELECT * FROM ProducerExperience')
  Future<List<ProducerExperienceEntity>> getAll();

  @Query('SELECT * FROM ProducerExperience WHERE producerExperienceId = :id')
  Future<ProducerExperienceEntity?> getById(int id);

  @Query('DELETE FROM ProducerExperience')
  Future<void> clear();

  @transaction
  Future<void> syncProducerExperience(List<ProducerExperienceEntity> items) async {
    await clear();
    await insertAll(items);
  }
}
