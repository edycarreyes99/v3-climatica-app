import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/gender_entity.dart';

@dao
abstract class GenderDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<GenderEntity> genders);

  @Query('SELECT * FROM Gender')
  Future<List<GenderEntity>> getAll();

  @Query('DELETE FROM Gender')
  Future<void> clear();

  @transaction
  Future<void> syncGender(List<GenderEntity> genders) async {
    await clear();
    await insertAll(genders);
  }
}
