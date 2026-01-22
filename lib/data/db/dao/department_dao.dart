import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/department_entity.dart';

@dao
abstract class DepartmentDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<DepartmentEntity> list);

  @Query('DELETE FROM Department')
  Future<void> clear();

  @transaction
  Future<void> syncDepartment(List<DepartmentEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM Department ORDER BY departmentId ASC')
  Future<List<DepartmentEntity>> getAll();

  @Query('SELECT * FROM Department WHERE departmentId = :departmentId')
  Future<DepartmentEntity?> getById(int departmentId);
}
