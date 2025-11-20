import 'dart:async';
import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:v3_climatica_app/core/enums/user_status_enum_converter.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum_converter.dart';
import 'package:v3_climatica_app/data/db/dao/country_dao.dart';
import 'package:v3_climatica_app/data/db/dao/onboarding_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_type_dao.dart';
import 'package:v3_climatica_app/data/db/entities/country_entity.dart';
import 'package:v3_climatica_app/data/db/entities/onboarding_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/core/enums/user_status_enum.dart';
import 'package:v3_climatica_app/data/db/entities/user_type_entity.dart';


// Import the generated part (without the .dart extension)
part 'app_database.g.dart'; // It's not an import, it's a 'part'

@TypeConverters([UserTypeEnumConverter, UserStatusEnumConverter])
@Database(
  version: 1,
  entities: [
    CountryEntity,
    OnboardingEntity,
    UserTypeEntity,
    UserEntity,
  ],
  views: [],
)
abstract class AppDatabase extends FloorDatabase {
  CountryDao get countryDao;
  OnboardingDao get onboardingDao;
  UserTypeDao get userTypeDao;
  UserDao get userDao;
}
