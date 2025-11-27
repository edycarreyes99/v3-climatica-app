import 'package:v3_climatica_app/data/db/dao/plot_dao.dart';
import 'package:v3_climatica_app/data/db/entities/plot_entity.dart';

class PlotRepository {
  final PlotDao _dao;

  PlotRepository(this._dao);

  Future<List<PlotEntity>> getAll() {
    final data = _dao.getAll();
    return data;
  }

  Future<int?> insert(PlotEntity plot) {
    return _dao.insert(plot);
  }

  Future<void> clear() {
    return _dao.clear();
  }

  Future<void> syncPlot(List<PlotEntity> plotList) {
    return _dao.syncPlot(plotList);
  }
}
