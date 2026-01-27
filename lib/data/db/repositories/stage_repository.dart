import 'package:v3_climatica_app/data/db/dao/stage_dao.dart';
import 'package:v3_climatica_app/data/db/entities/stage_entity.dart';

class StageRepository {
  final StageDao _dao;

  StageRepository(this._dao);

  Future<List<StageEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncStage(List<StageEntity> list) async {
    return _dao.syncStage(list);
  }
}
