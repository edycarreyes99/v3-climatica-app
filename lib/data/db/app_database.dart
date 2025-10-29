import 'dart:async';
import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:v3_climatica_app/data/db/dao/category_dao.dart';
import 'package:v3_climatica_app/data/db/dao/country_dao.dart';
import 'package:v3_climatica_app/data/db/entities/category_entity.dart';
import 'package:v3_climatica_app/data/db/entities/country_entity.dart';

// Importa la parte generada (sin el .dart al final)
part 'app_database.g.dart'; // NO es import, es 'part'

@Database(version: 1, entities: [CategoryEntity, CountryEntity], views: [ 
  ],
)
abstract class AppDatabase extends FloorDatabase {
  CategoryDao get categoryDao;
  CountryDao get countryDao;
}
