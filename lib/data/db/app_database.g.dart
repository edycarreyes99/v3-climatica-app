// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// **************************************************************************
// FloorGenerator
// **************************************************************************

abstract class $AppDatabaseBuilderContract {
  /// Adds migrations to the builder.
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations);

  /// Adds a database [Callback] to the builder.
  $AppDatabaseBuilderContract addCallback(Callback callback);

  /// Creates the database and initializes it.
  Future<AppDatabase> build();
}

// ignore: avoid_classes_with_only_static_members
class $FloorAppDatabase {
  /// Creates a database builder for a persistent database.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract databaseBuilder(String name) =>
      _$AppDatabaseBuilder(name);

  /// Creates a database builder for an in memory database.
  /// Information stored in an in memory database disappears when the process is killed.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract inMemoryDatabaseBuilder() =>
      _$AppDatabaseBuilder(null);
}

class _$AppDatabaseBuilder implements $AppDatabaseBuilderContract {
  _$AppDatabaseBuilder(this.name);

  final String? name;

  final List<Migration> _migrations = [];

  Callback? _callback;

  @override
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations) {
    _migrations.addAll(migrations);
    return this;
  }

  @override
  $AppDatabaseBuilderContract addCallback(Callback callback) {
    _callback = callback;
    return this;
  }

  @override
  Future<AppDatabase> build() async {
    final path = name != null
        ? await sqfliteDatabaseFactory.getDatabasePath(name!)
        : ':memory:';
    final database = _$AppDatabase();
    database.database = await database.open(
      path,
      _migrations,
      _callback,
    );
    return database;
  }
}

class _$AppDatabase extends AppDatabase {
  _$AppDatabase([StreamController<String>? listener]) {
    changeListener = listener ?? StreamController<String>.broadcast();
  }

  CategoryDao? _categoryDaoInstance;

  CountryDao? _countryDaoInstance;

  Future<sqflite.Database> open(
    String path,
    List<Migration> migrations, [
    Callback? callback,
  ]) async {
    final databaseOptions = sqflite.OpenDatabaseOptions(
      version: 1,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
        await callback?.onConfigure?.call(database);
      },
      onOpen: (database) async {
        await callback?.onOpen?.call(database);
      },
      onUpgrade: (database, startVersion, endVersion) async {
        await MigrationAdapter.runMigrations(
            database, startVersion, endVersion, migrations);

        await callback?.onUpgrade?.call(database, startVersion, endVersion);
      },
      onCreate: (database, version) async {
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `Categories` (`categoryId` INTEGER NOT NULL, `name` TEXT NOT NULL, PRIMARY KEY (`categoryId`))');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `Country` (`countryID` INTEGER NOT NULL, `name` TEXT NOT NULL, `entryNumber` INTEGER NOT NULL, `isoAlpha2Code` TEXT NOT NULL, PRIMARY KEY (`countryID`))');

        await callback?.onCreate?.call(database, version);
      },
    );
    return sqfliteDatabaseFactory.openDatabase(path, options: databaseOptions);
  }

  @override
  CategoryDao get categoryDao {
    return _categoryDaoInstance ??= _$CategoryDao(database, changeListener);
  }

  @override
  CountryDao get countryDao {
    return _countryDaoInstance ??= _$CountryDao(database, changeListener);
  }
}

class _$CategoryDao extends CategoryDao {
  _$CategoryDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _categoryEntityInsertionAdapter = InsertionAdapter(
            database,
            'Categories',
            (CategoryEntity item) => <String, Object?>{
                  'categoryId': item.categoryId,
                  'name': item.name
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<CategoryEntity> _categoryEntityInsertionAdapter;

  @override
  Future<List<CategoryEntity>> getAll() async {
    return _queryAdapter.queryList('SELECT * FROM Categories',
        mapper: (Map<String, Object?> row) => CategoryEntity(
            categoryId: row['categoryId'] as int, name: row['name'] as String));
  }

  @override
  Future<void> clear() async {
    await _queryAdapter.queryNoReturn('DELETE FROM Categories');
  }

  @override
  Future<void> insertAll(List<CategoryEntity> todos) async {
    await _categoryEntityInsertionAdapter.insertList(
        todos, OnConflictStrategy.replace);
  }

  @override
  Future<void> replaceAll(List<CategoryEntity> categories) async {
    if (database is sqflite.Transaction) {
      await super.replaceAll(categories);
    } else {
      await (database as sqflite.Database)
          .transaction<void>((transaction) async {
        final transactionDatabase = _$AppDatabase(changeListener)
          ..database = transaction;
        await transactionDatabase.categoryDao.replaceAll(categories);
      });
    }
  }
}

class _$CountryDao extends CountryDao {
  _$CountryDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _countryEntityInsertionAdapter = InsertionAdapter(
            database,
            'Country',
            (CountryEntity item) => <String, Object?>{
                  'countryID': item.countryID,
                  'name': item.name,
                  'entryNumber': item.entryNumber,
                  'isoAlpha2Code': item.isoAlpha2Code
                }),
        _countryEntityUpdateAdapter = UpdateAdapter(
            database,
            'Country',
            ['countryID'],
            (CountryEntity item) => <String, Object?>{
                  'countryID': item.countryID,
                  'name': item.name,
                  'entryNumber': item.entryNumber,
                  'isoAlpha2Code': item.isoAlpha2Code
                }),
        _countryEntityDeletionAdapter = DeletionAdapter(
            database,
            'Country',
            ['countryID'],
            (CountryEntity item) => <String, Object?>{
                  'countryID': item.countryID,
                  'name': item.name,
                  'entryNumber': item.entryNumber,
                  'isoAlpha2Code': item.isoAlpha2Code
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<CountryEntity> _countryEntityInsertionAdapter;

  final UpdateAdapter<CountryEntity> _countryEntityUpdateAdapter;

  final DeletionAdapter<CountryEntity> _countryEntityDeletionAdapter;

  @override
  Future<List<CountryEntity>> getAllCountries() async {
    return _queryAdapter.queryList('SELECT * FROM CountryEntity',
        mapper: (Map<String, Object?> row) => CountryEntity(
            countryID: row['countryID'] as int,
            name: row['name'] as String,
            entryNumber: row['entryNumber'] as int,
            isoAlpha2Code: row['isoAlpha2Code'] as String));
  }

  @override
  Future<CountryEntity?> findCountryById(int id) async {
    return _queryAdapter.query(
        'SELECT * FROM CountryEntity WHERE countryID = ?1',
        mapper: (Map<String, Object?> row) => CountryEntity(
            countryID: row['countryID'] as int,
            name: row['name'] as String,
            entryNumber: row['entryNumber'] as int,
            isoAlpha2Code: row['isoAlpha2Code'] as String),
        arguments: [id]);
  }

  @override
  Future<void> clearCountries() async {
    await _queryAdapter.queryNoReturn('DELETE FROM CountryEntity');
  }

  @override
  Future<void> insertCountry(CountryEntity country) async {
    await _countryEntityInsertionAdapter.insert(
        country, OnConflictStrategy.abort);
  }

  @override
  Future<void> insertCountries(List<CountryEntity> countries) async {
    await _countryEntityInsertionAdapter.insertList(
        countries, OnConflictStrategy.abort);
  }

  @override
  Future<void> updateCountry(CountryEntity country) async {
    await _countryEntityUpdateAdapter.update(country, OnConflictStrategy.abort);
  }

  @override
  Future<void> deleteCountry(CountryEntity country) async {
    await _countryEntityDeletionAdapter.delete(country);
  }
}
