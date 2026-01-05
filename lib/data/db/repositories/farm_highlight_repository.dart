import 'package:v3_climatica_app/data/db/dao/farm_highlight_dao.dart';
import 'package:v3_climatica_app/data/db/entities/farm_highlight_entity.dart';

class FarmHighlightRepository {
  final FarmHighlightDao _dao;

  FarmHighlightRepository(this._dao);

  Future<List<FarmHighlightEntity>> getAll() {
    final data = _dao.getAll();
    return data;
  }

  Future<void> syncFarmHighlight(List<FarmHighlightEntity> farms) {
    return _dao.syncFarmHighlight(farms);
  }
}
