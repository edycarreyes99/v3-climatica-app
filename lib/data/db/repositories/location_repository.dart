import 'package:v3_climatica_app/data/db/dao/location_dao.dart';
import 'package:v3_climatica_app/data/db/entities/location_entity.dart';

class LocationRepository {
  final LocationDao _locationDao;

  LocationRepository(this._locationDao);

  Future<List<LocationEntity>> getByUserId(int userId) {
    return _locationDao.getByUserId(userId);
  }

  Future<LocationEntity?> getByLatLang(double latitude, double longitude) {
    return _locationDao.getByLatLang(latitude, longitude);
  }

  Future<LocationEntity?> getById(int locationId) {
    return _locationDao.getById(locationId);
  }

  Future<void> insert(LocationEntity location) {
    return _locationDao.insertLocation(location);
  }

  Future<void> syncLocation(List<LocationEntity> locations) {
    return _locationDao.syncLocations(locations);
  }

  Future<void> delete(int locationId) {
    return _locationDao.deleteById(locationId);
  }
}
