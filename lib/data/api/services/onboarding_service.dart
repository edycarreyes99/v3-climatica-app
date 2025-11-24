import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/onboarding/onboarding_response.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class OnboardingService {
  final Dio dio;
  final AuthPreferences authPreferences;

  OnboardingService({required this.dio, required this.authPreferences});

  Future<OnboardingResponse> syncOnboarding() async {
    try {
      // get is global preference
      final bool isGlobal = authPreferences.getIsGlobalAPP();

      // Call api
      final response = await dio.get(
        '/onboarding/syncOnboarding/$isGlobal',
        options: Options(headers: {'Accept': 'application/json'}),
      );

      // convert response
      return OnboardingResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Onboarding sync failed (HTTP $status): ${e.message}');
    } catch (e) {
      throw Exception('Parsing failed: $e');
    }
  }
}
