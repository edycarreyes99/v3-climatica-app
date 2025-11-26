import 'package:v3_climatica_app/data/api/controllers/crop_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/crop/crop_sync_response.dart';
import 'package:v3_climatica_app/data/db/dao/crop_dao.dart';
import 'package:v3_climatica_app/data/db/entities/crop_entity.dart';

class CropRepository {
  final CropDao _dao;
  final CropController _controller;

  CropRepository(this._dao, this._controller);

  Future<List<CropEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncCrops() async {
    final CropSyncResponse response = await _controller.syncCrop();

    final List<CropEntity> listCrop = response.data.map((dto) {
      return CropEntity(
        cropId: dto.cropId,
        name: dto.name,
        imageUrl: dto.imageUrl,
        status: dto.status,
      );
    }).toList();

    return _dao.syncCrop(listCrop);
  }
}
