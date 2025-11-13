import 'package:v3_climatica_app/data/api/dtos/onboarding/onboarding_response.dart';
import 'package:v3_climatica_app/data/api/services/onboarding_service.dart';

class OnboardingController {
  final OnboardingService api;

  OnboardingController({required this.api});

  Future<OnboardingResponse> syncOnboarding() async {
    try {
      final result = await api.syncOnboarding();
      return result;
    } catch (e) {
      rethrow;
    }
  }
}
