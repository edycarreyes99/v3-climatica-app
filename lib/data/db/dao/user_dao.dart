import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_type_entity.dart';

@dao
abstract class UserDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insert(UserEntity entity);

  @Query("SELECT * FROM User WHERE userId = :id")
  Future<UserEntity?> getById(int id);
}
