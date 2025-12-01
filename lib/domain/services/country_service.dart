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

}
