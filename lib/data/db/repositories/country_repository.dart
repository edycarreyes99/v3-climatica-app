import 'package:v3_climatica_app/data/db/dao/country_dao.dart';
import 'package:v3_climatica_app/data/db/entities/country_entity.dart';

class CountryRepository {
  final CountryDao _dao;

  CountryRepository(this._dao);

  Future<List<CountryEntity>> getAll() {
    return _dao.getAll();
  }

  Future<CountryEntity?> getById(int id) {
    return _dao.getById(id);
  }

  Future<void> syncCountry(List<CountryEntity> list) async {
    return _dao.syncCountry(list);
  }
}
