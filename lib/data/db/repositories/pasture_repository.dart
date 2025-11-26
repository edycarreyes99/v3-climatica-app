import 'package:v3_climatica_app/data/api/controllers/pasture_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/pasture/pasture_sync_response.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_dao.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_entity.dart';

class PastureRepository {
  final PastureDao _dao;
  final PastureController _controller;

  PastureRepository(this._dao, this._controller);

  Future<List<PastureEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncPasture() async {
    final PastureSyncResponse response = await _controller.syncPasture();

    final List<PastureEntity> listPasture = response.data.map((dto) {
      return PastureEntity(
        pastureId: dto.pastureId,
        name: dto.name,
        imageUrl: dto.imageUrl,
        status: dto.status,
      );
    }).toList();

    return _dao.syncPasture(listPasture);
  }
}
