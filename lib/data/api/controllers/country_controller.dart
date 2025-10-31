import 'package:v3_climatica_app/data/api/dtos/country/country_sync_response.dart';
import 'package:v3_climatica_app/data/api/services/country_service.dart';

class CountryController {
  final CountryService api;

  CountryController({required this.api});

  Future<CountrySyncResponse> syncCountry() async {
    try {
      final result = await api.syncCountry();
      return result;
    } catch (e) {
      rethrow;
    }
  }
}
