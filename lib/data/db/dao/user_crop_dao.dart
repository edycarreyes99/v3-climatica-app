import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_crop_entity.dart';

@dao
abstract class UserCropDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<UserCropEntity> list);

  /// Clears all stored usercrop data.
  @Query('DELETE FROM UserCrop')
  Future<void> clear();

  @transaction
  Future<void> syncUserCrop(List<UserCropEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM UserCrop ORDER BY id ASC')
  Future<List<UserCropEntity>> getAll();

  // Function to update user Crops based on a list of Crop IDs and remove all
  // temporarily when syncing this function change
  @transaction
  Future<void> updateUserCrop(List<UserCropEntity> userCropList) async {
    await clear();
    await insertAll(userCropList);
  }
}
