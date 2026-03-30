import 'package:v3_climatica_app/data/db/dao/producer_experience_dao.dart';
import 'package:v3_climatica_app/data/db/entities/producer_experience_entity.dart';

class ProducerExperienceRepository {
  final ProducerExperienceDao _dao;

  ProducerExperienceRepository(this._dao);

  Future<List<ProducerExperienceEntity>> getAll() => _dao.getAll();

  Future<ProducerExperienceEntity?> getById(int id) => _dao.getById(id);

  Future<void> syncProducerExperience(List<ProducerExperienceEntity> items) =>
      _dao.syncProducerExperience(items);
}
