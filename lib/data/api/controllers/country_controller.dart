import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/country/country_sync_response.dart';

class CountryController {
  final Dio dio;

  CountryController({required this.dio});

  /// Calls the API endpoint to sync country catalog.
  Future<CountrySyncResponse> syncCountry() async {
    try {
      final response = await dio.get('/country/syncCountry');

      return CountrySyncResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Country sync failed (HTTP $status): ${e.message}');
    } catch (e) {
      throw Exception('Parsing failed: $e');
    }
  }
}
