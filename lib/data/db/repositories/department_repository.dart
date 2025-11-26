import 'package:v3_climatica_app/data/db/dao/country_department_dao.dart';
import 'package:v3_climatica_app/data/db/entities/department_entity.dart';

class DepartmentRepository {
  final DepartmentDao _dao;

  DepartmentRepository(this._dao);

  Future<List<DepartmentEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncDepartment(
    List<DepartmentEntity> listCountryDepartment,
  ) {
    return _dao.syncDepartment(listCountryDepartment);
  }
}
