import 'package:v3_climatica_app/data/db/repositories/onboarding_repository.dart';
import 'package:v3_climatica_app/domain/models/onboarding_model.dart';

class OnboardingService {
  final OnboardingRepository onboardingRepository;

  OnboardingService({
    required this.onboardingRepository
  });

  /// Loads onboarding items from the local database and converts them to domain models.
  Future<List<OnboardingModel>> loadOnboarding() async {
    final entities = await onboardingRepository.getAll();

    return entities.map((e) {
      return OnboardingModel(
        title: e.title,
        description: e.description,
        image: e.image,
      );
    }).toList();
  }

}
