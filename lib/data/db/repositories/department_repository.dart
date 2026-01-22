import 'package:v3_climatica_app/data/db/dao/department_dao.dart';
import 'package:v3_climatica_app/data/db/entities/department_entity.dart';

class DepartmentRepository {
  final DepartmentDao _dao;

  DepartmentRepository(this._dao);

  Future<List<DepartmentEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncDepartment(
    List<DepartmentEntity> listDepartment,
  ) {
    return _dao.syncDepartment(listDepartment);
  }

  Future<DepartmentEntity?> getById(int departmentId) {
    return _dao.getById(departmentId);
  }
}
