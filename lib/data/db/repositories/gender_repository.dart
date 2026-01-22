import 'package:v3_climatica_app/data/db/dao/gender_dao.dart';
import 'package:v3_climatica_app/data/db/entities/gender_entity.dart';

class GenderRepository {
  final GenderDao _dao;

  GenderRepository(this._dao);

  Future<List<GenderEntity>> getAll() => _dao.getAll();

  Future<void> syncGender(List<GenderEntity> genders) => _dao.syncGender(genders);
}
