import 'package:v3_climatica_app/data/api/controllers/country_controller.dart';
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
        countryId: e.countryId,
        name: e.name,
        isoAlpha2Code: e.isoAlpha2Code,
        entryNumber: e.entryNumber,
        phoneDigits: e.phoneDigits,
      );
    }).toList();
  }

}
