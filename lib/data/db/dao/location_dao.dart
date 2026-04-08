import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/location_entity.dart';
import 'package:v3_climatica_app/data/db/queries/location_selector_query.dart';

@dao
abstract class LocationDao {
  @Query('SELECT * FROM Location WHERE userId = :userId')
  Future<List<LocationEntity>> getAllByUserId(int userId);

  @Query('SELECT * FROM Location WHERE latitude = :latitude AND longitude = :longitude LIMIT 1')
  Future<LocationEntity?> getByLatLang(double latitude, double longitude);

  @Query('SELECT * FROM Location WHERE locationId = :locationId')
  Future<LocationEntity?> getById(int locationId);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insert(LocationEntity location);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<LocationEntity> locations);

  @Query('DELETE FROM Location WHERE locationId = :locationId')
  Future<void> deleteById(int locationId);

  @Query('DELETE FROM Location')
  Future<void> deleteAll();

  @transaction
  Future<void> syncLocations(List<LocationEntity> locations) async {
    await deleteAll();
    await insertAll(locations);
  }

  @Query('''
  SELECT 
    l.locationId,
    l.name,
    l.latitude,
    l.longitude,
    l.plantingArea,
    d.name AS departmentName,
    mu.name AS measurementUnitName
  FROM Location l
  LEFT JOIN Department d ON l.departmentId = d.departmentId
  LEFT JOIN MeasurementUnit mu ON l.measurementUnitId = mu.measurementUnitId
  WHERE l.userId = :userId
  ''')
  Future<List<LocationSelectorQuery>> getSelectorLocations(int userId);
}
