import 'dart:async';
import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:v3_climatica_app/data/db/dao/country_dao.dart';
import 'package:v3_climatica_app/data/db/dao/department_dao.dart';
import 'package:v3_climatica_app/data/db/dao/crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/farm_highlight_dao.dart';
import 'package:v3_climatica_app/data/db/dao/land_tenure_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/measurement_unit_dao.dart';
import 'package:v3_climatica_app/data/db/dao/onboarding_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_dao.dart';
import 'package:v3_climatica_app/data/db/dao/country_service_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/farm_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_pasture_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_type_dao.dart';
import 'package:v3_climatica_app/data/db/entities/department_entity.dart';
import 'package:v3_climatica_app/data/db/entities/country_entity.dart';
import 'package:v3_climatica_app/data/db/entities/crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_highlight_entity.dart';
import 'package:v3_climatica_app/data/db/entities/land_tenure_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/measurement_unit_entity.dart';
import 'package:v3_climatica_app/data/db/entities/onboarding_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_entity.dart';
import 'package:v3_climatica_app/data/db/entities/country_service_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_pasture_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_type_entity.dart';

import 'entities/farm_entity.dart';


// Import the generated part (without the .dart extension)
part 'app_database.g.dart'; // It's not an import, it's a 'part'

@Database(
  version: 1,
  entities: [
    CountryEntity,
    OnboardingEntity,
    CropEntity,
    LivestockEntity,
    PastureEntity,
    UserEntity,
    UserTypeEntity,
    UserCropEntity,
    UserLivestockEntity,
    UserPastureEntity,
    CountryServiceEntity,
    DepartmentEntity,
    FarmEntity,
    LandTenureEntity,
    MeasurementUnitEntity,
    FarmHighlightEntity
  ],
  views: [],
)
abstract class AppDatabase extends FloorDatabase {
  CountryDao get countryDao;
  OnboardingDao get onboardingDao;
  CropDao get cropDao;
  LivestockDao get livestockDao;
  PastureDao get pastureDao;
  UserTypeDao get userTypeDao;
  UserDao get userDao;
  DepartmentDao get departmentDao;
  UserCropDao get userCropDao;
  UserLivestockDao get userLivestockDao;
  UserPastureDao get userPastureDao;
  CountryServiceDao get countryServiceDao;
  FarmDao get farmDao;
  LandTenureDao get landTenureDao;
  MeasurementUnitDao get measurementUnitDao;
  FarmHighlightDao get farmHighlightDao;
}
