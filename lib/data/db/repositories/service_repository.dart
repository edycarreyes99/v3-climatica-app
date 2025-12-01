import 'package:v3_climatica_app/data/db/dao/service_dao.dart';
import 'package:v3_climatica_app/data/db/entities/service_entity.dart';

class ServiceRepository {
  final ServiceDao _dao;

  ServiceRepository(this._dao);

  Future<List<ServiceEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncService(List<ServiceEntity> list) async {
    return _dao.syncService(list);
  }
}
