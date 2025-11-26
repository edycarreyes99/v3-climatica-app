import 'package:v3_climatica_app/data/api/controllers/country_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/country/country_sync_response.dart';
import 'package:v3_climatica_app/data/db/dao/country_dao.dart';
import 'package:v3_climatica_app/data/db/entities/country_entity.dart';

class CountryRepository {
  final CountryDao _dao;
  final CountryController _controller;

  CountryRepository(this._dao, this._controller);

  Future<List<CountryEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncCountries() async {
    final CountrySyncResponse response = await _controller.syncCountry();

    final List<CountryEntity> list = response.data.map((dto) {
      return CountryEntity(
        countryId: dto.countryId,
        name: dto.name,
        entryNumber: dto.entryNumber,
        isoAlpha2Code: dto.isoAlpha2Code,
        phoneDigits: dto.phoneDigits,
        status: dto.status,
      );
    }).toList();

    return _dao.syncCountry(list);
  }
}
