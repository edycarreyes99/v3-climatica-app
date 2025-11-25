import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/country_department_entity.dart';

@dao
abstract class CountryDepartmentDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<CountryDepartmentEntity> list);

  @Query('DELETE FROM CountryDepartment')
  Future<void> clear();

  @transaction
  Future<void> syncOnboarding(List<CountryDepartmentEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM CountryDepartment ORDER BY countryDepartmentId ASC')
  Future<List<CountryDepartmentEntity>> getAll();
}
