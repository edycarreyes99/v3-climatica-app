import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_entity.dart';

@dao
abstract class LivestockDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<LivestockEntity> list);

  /// Clears all stored livestock data.
  @Query('DELETE FROM Livestock')
  Future<void> clear();

  @transaction
  Future<void> syncLivestock(List<LivestockEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM Livestock ORDER BY livestockId ASC')
  Future<List<LivestockEntity>> getAll();

  @Query('''
  SELECT l.*
  FROM Livestock l
  INNER JOIN UserLivestock ul 
    ON l.livestockId = ul.livestockId
  WHERE ul.userId = :userId
  ''')
  Future<List<LivestockEntity>> getLivestockByUserId(int userId);
}
