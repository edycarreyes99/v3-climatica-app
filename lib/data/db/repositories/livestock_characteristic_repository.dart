import 'package:v3_climatica_app/data/db/dao/livestock_characteristic_dao.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_characteristic_entity.dart';

class LivestockCharacteristicRepository {
  final LivestockCharacteristicDao _dao;

  LivestockCharacteristicRepository(this._dao);

  Future<List<LivestockCharacteristicEntity>> getAll() => _dao.getAll();

  Future<List<LivestockCharacteristicEntity>> getAllByLivestockId(int livestockId) =>
      _dao.getAllByLivestockId(livestockId);

  Future<void> syncLivestockCharacteristic(List<LivestockCharacteristicEntity> items) =>
      _dao.syncLivestockCharacteristic(items);
}
