import 'package:v3_climatica_app/data/db/dao/livestock_birth_weight_dao.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_birth_weight_entity.dart';

class LivestockBirthWeightRepository {
  final LivestockBirthWeightDao _dao;

  LivestockBirthWeightRepository(this._dao);

  Future<List<LivestockBirthWeightEntity>> getAll() => _dao.getAll();

  Future<List<LivestockBirthWeightEntity>> getAllByLivestockId(int livestockId) =>
      _dao.getAllByLivestockId(livestockId);

  Future<void> syncLivestockBirthWeight(List<LivestockBirthWeightEntity> items) =>
      _dao.syncLivestockBirthWeight(items);
}
