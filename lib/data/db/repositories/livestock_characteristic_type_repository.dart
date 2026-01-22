import 'package:v3_climatica_app/data/db/dao/livestock_characteristic_type_dao.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_characteristic_type_entity.dart';

class LivestockCharacteristicTypeRepository {
  final LivestockCharacteristicTypeDao _dao;

  LivestockCharacteristicTypeRepository(this._dao);

  Future<List<LivestockCharacteristicTypeEntity>> getAll() => _dao.getAll();

  Future<void> syncLivestockCharacteristicType(List<LivestockCharacteristicTypeEntity> items) =>
      _dao.syncLivestockCharacteristicType(items);
}
