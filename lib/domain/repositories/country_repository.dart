import 'package:v3_climatica_app/data/api/services/country_service.dart';
import 'package:v3_climatica_app/data/api/dtos/country/country_sync_response.dart';
import 'package:v3_climatica_app/data/db/dao/country_dao.dart';
import 'package:v3_climatica_app/data/db/entities/country_entity.dart';


class CountryRepository {
  final CountryDao _dao;
  final CountryService _api;

  CountryRepository(this._dao, this._api);

  /// Sycnhronizes country data between the API and the local Floor database.
  Future<List<CountryEntity>> syncCountry() async {
    // 1️⃣ Call the API to fetch country data
    final CountrySyncResponse response = await _api.syncCountry();

    // 2️⃣ Map DTOs to CountryEntity objects
    final List<CountryEntity> countries = response.data.map((dto) {
      return CountryEntity(
        countryId: dto.countryId,
        name: dto.name,
        entryNumber: dto.entryNumber,
        isoAlpha2Code: dto.isoAlpha2Code,
        phoneDigits: dto.phoneDigits,
        status: dto.status,
      );
    }).toList();

  
    // 3️⃣ replace local database data with the fetched data
    await _dao.syncCountry(countries);

    // 4️⃣ return the list of synchronized countries
    return countries;
  }

  /// gets all local countries from the database
  Future<List<CountryEntity>> getAllCountries() async {
    return await _dao.getAll();
  }

}
