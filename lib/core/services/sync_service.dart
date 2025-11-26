import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/data/db/repositories/country_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/onboarding_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_type_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_repository.dart';

class SyncService {
  Future<void> syncAll() async {
    // Country
    final countryRepo = locator<CountryRepository>();
    await countryRepo.syncCountries();

    // Onboarding
    final onboardingRepo = locator<OnboardingRepository>();
    await onboardingRepo.syncOnboarding();

    // UserType
    final userTypeRepo = locator<UserTypeRepository>();
    await userTypeRepo.syncUserTypes();

    // User
    final userRepo = locator<UserRepository>();
    await userRepo.syncUserInformation();

    // Crop.
    await locator<CropRepository>().syncCrops();
    await locator<LivestockRepository>().syncLivestock();
    await locator<PastureRepository>().syncPasture();

    // Usuario intereses
    await locator<UserCropRepository>().syncUserCrops();
    await locator<UserLivestockRepository>().syncUserLivestock();
    await locator<UserPastureRepository>().syncUserPastures();
  }
}
