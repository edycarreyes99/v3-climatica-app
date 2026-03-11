import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';

@dao
abstract class UserDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insert(UserEntity entity);

  @Query("SELECT * FROM User WHERE userId = :id")
  Future<UserEntity?> getById(int id);

  @Query(
    "UPDATE User SET userTypeId = :userTypeId, userOnboardingState = :userOnboardingState, resilienceLevelId = :resilienceLevelId, resilienceScore = :resilienceScore WHERE userId = :userId"
  )
  Future<void> updateUserInformation(
    int userTypeId,
    int userOnboardingState,
    int resilienceLevelId,
    int resilienceScore,
    int userId,
  );

  @Query(
    "UPDATE User SET resilienceLevelId = :resilienceLevelId, resilienceScore = :resilienceScore WHERE userId = :userId"
  )
  Future<void> updateUserResilience(
    int resilienceLevelId,
    int resilienceScore,
    int userId,
  );

  @Update(onConflict: OnConflictStrategy.replace)
  Future<void> updateProfile(UserEntity user);

  @Query("UPDATE User SET phoneNumber = :phoneNumber WHERE userId = :userId")
  Future<void> updatePhoneNumber(int userId, String phoneNumber);

  @Query("SELECT userOnboardingState FROM User WHERE userId = :id")
  Future<int?> getUserOboardingState(int id);
}
