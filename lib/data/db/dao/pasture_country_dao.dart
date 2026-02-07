import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_country_entity.dart';

@dao
abstract class PastureCountryDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<PastureCountryEntity> list);

  @Query('SELECT * FROM PastureCountry')
  Future<List<PastureCountryEntity>> getAll();

  @Query('DELETE FROM PastureCountry')
  Future<void> clear();

  @transaction
  Future<void> syncPastureCountry(List<PastureCountryEntity> list) async {
    await clear();
    await insertAll(list);
  }
}
