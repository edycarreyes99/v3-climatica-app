import 'package:floor/floor.dart';

import '../entities/land_tenure_entity.dart';

@dao
abstract class LandTenureDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<LandTenureEntity> landTenure);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int?> insert(LandTenureEntity measurementUnit);

  @Query('SELECT * FROM LandTenure')
  Future<List<LandTenureEntity>> getAll();

  @Query('DELETE FROM LandTenure')
  Future<void> clear();

  @transaction
  Future<void> syncLandTenure(List<LandTenureEntity> landTenureEntities) async {
    await clear();
    await insertAll(landTenureEntities);
  }

  @Query('SELECT * FROM LandTenure WHERE landTenureId = :id')
  Future<LandTenureEntity?> getById(int id);
}
