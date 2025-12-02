import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/plot_entity.dart';

@dao
abstract class PlotDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<PlotEntity> list);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int?> insert(PlotEntity plot);

  @Query('SELECT * FROM Plot')
  Future<List<PlotEntity>> getAll();

  @Query('DELETE FROM Plot')
  Future<void> clear();

  Future<void> syncPlot(List<PlotEntity> plotList) async {
    await clear();
    await insertAll(plotList);
  }
}
