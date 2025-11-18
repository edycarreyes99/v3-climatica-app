import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';

@dao
abstract class UserDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insert(UserEntity entity);

  @Update(onConflict: OnConflictStrategy.replace)
  Future<void> update(UserEntity entity);

  @Query("SELECT * FROM User")
  Future<List<UserEntity>> getAll();

  @Query("SELECT * FROM User WHERE userId = :id")
  Future<UserEntity?> getById(int id);

  @Query('DELETE FROM User')
  Future<void> clear();

  @Query("UPDATE User SET userType = :userType WHERE userId = :userId")
  Future<void> updateMyUserType(int userType, int userId);
}
