import 'package:v3_climatica_app/data/db/dao/pasture_country_dao.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_country_entity.dart';

class PastureCountryRepository {
  final PastureCountryDao _dao;

  PastureCountryRepository(this._dao);

  Future<List<PastureCountryEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncPastureCountry(List<PastureCountryEntity> list) async {
    return _dao.syncPastureCountry(list);
  }
}
