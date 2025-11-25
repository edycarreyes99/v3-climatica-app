import 'package:v3_climatica_app/data/db/dao/country_department_dao.dart';
import 'package:v3_climatica_app/data/db/entities/country_department_entity.dart';

class CountryDepartmentRepository {
  final CountryDepartmentDao _dao;

  CountryDepartmentRepository(this._dao);

  Future<List<CountryDepartmentEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncCountryDepartment(
    List<CountryDepartmentEntity> listCountryDepartment,
  ) {
    return _dao.syncOnboarding(listCountryDepartment);
  }
}
