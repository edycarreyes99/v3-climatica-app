import 'package:v3_climatica_app/data/db/dao/country_service_dao.dart';
import 'package:v3_climatica_app/data/db/entities/country_service_entity.dart';

class CountryServiceRepository {
  final CountryServiceDao _dao;

  CountryServiceRepository(this._dao);

  Future<List<CountryServiceEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncContryService(List<CountryServiceEntity> list) async {
    return _dao.syncCountryService(list);
  }
}
