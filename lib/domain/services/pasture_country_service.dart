import 'package:v3_climatica_app/data/db/repositories/pasture_country_repository.dart';
import 'package:v3_climatica_app/domain/models/pasture_country_model.dart';

class PastureCountryService {
  final PastureCountryRepository repository;

  PastureCountryService({required this.repository});

  Future<List<PastureCountryModel>> loadPastureCountries() async {
    final entities = await repository.getAll();
    return entities
        .map((e) => PastureCountryModel(
              pastureId: e.pastureId,
              countryId: e.countryId,
              name: e.name,
            ))
        .toList();
  }
}
