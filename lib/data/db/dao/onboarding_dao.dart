import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/onboarding_entity.dart';

@dao
abstract class OnboardingDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<OnboardingEntity> list);

  /// Clears all stored oboarding data.
  @Query('DELETE FROM Onboarding')
  Future<void> clear();

  @transaction
  Future<void> syncOnboarding(List<OnboardingEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM Onboarding ORDER BY onboardingId ASC')
  Future<List<OnboardingEntity>> getAll();
}
