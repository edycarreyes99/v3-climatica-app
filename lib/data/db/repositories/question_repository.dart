import 'package:v3_climatica_app/data/db/dao/question_dao.dart';
import 'package:v3_climatica_app/data/db/entities/question_entity.dart';

class QuestionRepository {
  final QuestionDao _dao;

  QuestionRepository(this._dao);

  Future<QuestionEntity?> getById(int id) {
    return _dao.getById(id);
  }

  Future<List<QuestionEntity>> getAllByAssessmentId(int assessmentId) {
    return _dao.getAllByAssessmentId(assessmentId);
  }

  Future<List<QuestionEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncQuestion(List<QuestionEntity> list) async {
    return _dao.syncQuestion(list);
  }
}
