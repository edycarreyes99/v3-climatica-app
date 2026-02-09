import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_entity.dart';

@dao
abstract class PastureDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<PastureEntity> list);

  /// Clears all stored pasture data.
  @Query('DELETE FROM Pasture')
  Future<void> clear();

  @transaction
  Future<void> syncPasture(List<PastureEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM Pasture ORDER BY pastureId ASC')
  Future<List<PastureEntity>> getAll();

  @Query('''
  SELECT p.*
  FROM Pasture p
  INNER JOIN UserPasture up 
    ON p.pastureId = up.pastureId
  WHERE up.userId = :userId
  ''')
  Future<List<PastureEntity>> getPastureByUserId(int userId);

  @Query('SELECT * FROM Pasture WHERE pastureId = :pastureId')
  Future<PastureEntity?> getById(int pastureId);
}
