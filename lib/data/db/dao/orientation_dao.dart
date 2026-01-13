import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/orientation_entity.dart';

@dao
abstract class OrientationDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<OrientationEntity> items);

  @Query('SELECT * FROM Orientation')
  Future<List<OrientationEntity>> getAll();

  @Query('DELETE FROM Orientation')
  Future<void> clear();

  @transaction
  Future<void> syncOrientation(List<OrientationEntity> items) async {
    await clear();
    await insertAll(items);
  }
}
