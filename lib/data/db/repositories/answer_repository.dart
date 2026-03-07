import 'package:v3_climatica_app/data/db/dao/answer_dao.dart';
import 'package:v3_climatica_app/data/db/entities/answer_entity.dart';

class AnswerRepository {
  final AnswerDao _dao;

  AnswerRepository(this._dao);

  Future<AnswerEntity?> getById(String id) {
    return _dao.getById(id);
  }

  Future<List<AnswerEntity>> getAllBySubmissionId(int submissionId) {
    return _dao.getAllBySubmissionId(submissionId);
  }

  Future<List<AnswerEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncAnswer(List<AnswerEntity> list) async {
    return _dao.syncAnswer(list);
  }
}
