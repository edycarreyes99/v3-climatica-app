import 'package:v3_climatica_app/data/api/dtos/plot/insert_plot_response.dart';
import 'package:v3_climatica_app/data/db/dao/plot_dao.dart';
import 'package:v3_climatica_app/data/db/entities/plot_entity.dart';

class PlotRepository {
  final PlotDao _dao;

  PlotRepository(this._dao);

  Future<List<PlotEntity>> getAll() {
    final data = _dao.getAll();
    return data;
  }

  Future<bool> insert(PlotEntity plot) async {
    final insert = await _dao.insert(plot);
    return insert != null;
  }

  Future<void> clear() {
    return _dao.clear();
  }

  Future<void> syncPlot(List<PlotEntity> plotList) {
    return _dao.syncPlot(plotList);
  }
}
