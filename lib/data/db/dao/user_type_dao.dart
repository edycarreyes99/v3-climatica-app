import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_type_entity.dart';

@dao
abstract class UserTypeDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<UserTypeEntity> list);

  @Query('DELETE FROM UserType')
  Future<void> clear();

  Future<void> syncUserType(List<UserTypeEntity> userTypesList) async {
    await clear();
    await insertAll(userTypesList);
  }

  @Query('SELECT * FROM UserType')
  Future<List<UserTypeEntity>> getAll();
}
