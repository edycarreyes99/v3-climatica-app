import 'package:v3_climatica_app/data/db/repositories/country_service_repository.dart';
import 'package:v3_climatica_app/domain/models/service_model.dart';

class CountryServiceService {
  final CountryServiceRepository countryServiceRepository;

  CountryServiceService({required this.countryServiceRepository});

  /// Loads Services from the local database and converts to domain models.
  Future<List<CountryServiceModel>> loadCountryService() async {
    final entities = await countryServiceRepository.getAll();

    return entities.map((e) {
      return CountryServiceModel(
        serviceId: e.serviceId,
        name: e.name,
        nameKey: e.nameKey
      );
    }).toList();
  }
}
