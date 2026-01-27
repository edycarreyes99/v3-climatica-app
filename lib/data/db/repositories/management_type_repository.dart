import 'package:v3_climatica_app/data/db/dao/management_type_dao.dart';
import 'package:v3_climatica_app/data/db/entities/management_type_entity.dart';

class ManagementTypeRepository {
  final ManagementTypeDao _dao;

  ManagementTypeRepository(this._dao);

  Future<List<ManagementTypeEntity>> getAll() => _dao.getAll();

  Future<void> syncManagementType(List<ManagementTypeEntity> items) => _dao.syncManagementType(items);
}
