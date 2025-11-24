import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_pasture_entity.dart';

@dao
abstract class UserPastureDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<UserPastureEntity> list);

  /// Clears all stored userpasture data.
  @Query('DELETE FROM UserPasture')
  Future<void> clear();

  @transaction
  Future<void> syncUserPasture(List<UserPastureEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM UserPasture ORDER BY id ASC')
  Future<List<UserPastureEntity>> getAll();

  // Function to update user pastures based on a list of pasture IDs and remove all 
  // temporarily when syncing this function change
  @transaction
  Future<void> updateUserPasture(List<UserPastureEntity> userPastureList) async {
    await clear();
    await insertAll(userPastureList);
  }
}
