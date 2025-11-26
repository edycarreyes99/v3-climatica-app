import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';

@dao
abstract class UserDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insert(UserEntity entity);

  @Query("SELECT * FROM User WHERE userId = :id")
  Future<UserEntity?> getById(int id);

  @Query("UPDATE User SET modified = :modified WHERE userId = :userId")
  Future<void> updateModified(int userId, bool modified);

  @Query(
    "UPDATE User SET userTypeId = :userTypeId, modified = 1  WHERE userId = :userId",
  )
  Future<void> updateUserType(int userId, int userTypeId);

  @Query(
    "UPDATE User SET userOnboardingState = :userOnboardingState, modified = 1  WHERE userId = :userId",
  )
  Future<void> updateUserOnboardingState(int userId, int userOnboardingState);

  @Query("SELECT userOnboardingState FROM User WHERE userId = :id")
  Future<int?> getUserOboardingState(int id);
}
