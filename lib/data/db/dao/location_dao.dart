import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/location_entity.dart';

@dao
abstract class LocationDao {
  @Query('SELECT * FROM Location WHERE userId = :userId')
  Future<List<LocationEntity>> getByUserId(int userId);

  @Query('SELECT * FROM Location WHERE latitude = :latitude AND longitude = :longitude LIMIT 1')
  Future<LocationEntity?> getByLatLang(double latitude, double longitude);

  @Query('SELECT * FROM Location WHERE locationId = :locationId')
  Future<LocationEntity?> getById(int locationId);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertLocation(LocationEntity location);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertLocations(List<LocationEntity> locations);

  @delete
  Future<void> deleteLocation(LocationEntity location);

  @Query('DELETE FROM Location WHERE locationId = :locationId')
  Future<void> deleteById(int locationId);

  @Query('DELETE FROM Location')
  Future<void> deleteAll();

  @transaction
  Future<void> syncLocations(List<LocationEntity> locations) async {
    await deleteAll();
    await insertLocations(locations);
  }
}
