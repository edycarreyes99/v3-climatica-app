import 'package:v3_climatica_app/data/api/controllers/livestock_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/livestock/livestock_sync_response.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_dao.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_entity.dart';

class LivestockRepository {
  final LivestockDao _dao;
  final LivestockController _controller;

  LivestockRepository(this._dao, this._controller);

  Future<List<LivestockEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncLivestock() async {
    
    final LivestockSyncResponse response = await _controller.syncLivestock();

    final List<LivestockEntity> livestock = response.data.map((dto) {
      return LivestockEntity(
        livestockId: dto.livestockId,
        name: dto.name,
        imageUrl: dto.imageUrl,
        status: dto.status,
      );
    }).toList();

    return _dao.syncLivestock(livestock);
  }
}
