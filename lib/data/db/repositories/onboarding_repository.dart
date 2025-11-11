import 'package:v3_climatica_app/data/db/dao/onboarding_dao.dart';
import 'package:v3_climatica_app/data/db/entities/onboarding_entity.dart';

class OnboardingRepository {
  final OnboardingDao _dao;

  OnboardingRepository(this._dao);

  Future<List<OnboardingEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncOnboarding(List<OnboardingEntity> listOnboarding) {
    return _dao.syncOnboarding(listOnboarding);
  }
}
