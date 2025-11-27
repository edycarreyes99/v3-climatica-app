import 'package:v3_climatica_app/data/api/controllers/country_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/country/country_sync_response.dart';
import 'package:v3_climatica_app/data/db/entities/country_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/country_repository.dart';
import 'package:v3_climatica_app/domain/models/country_model.dart';

class CountryService {
  final CountryRepository countryRepository;
  final CountryController countryController;

  CountryService({
    required this.countryRepository,
    required this.countryController,
  });

  /// Loads contries from the local database and converts to domain models.
  Future<List<CountryModel>> loadCountry() async {
    final entities = await countryRepository.getAll();

    return entities.map((e) {
      return CountryModel(
        name: e.name,
        isoAlpha2Code: e.isoAlpha2Code,
        phoneCode: e.entryNumber.toString(),
        phoneDigits: e.phoneDigits,
      );
    }).toList();
  }

  /// Syncs contries from API and persists them to the local database.
  Future<void> syncCountry() async {
    final CountrySyncResponse response = await countryController.syncCountry();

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
    await countryRepository.syncCountry(list);
  }
}
