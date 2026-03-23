import 'package:v3_climatica_app/data/db/dao/assessment_dao.dart';
import 'package:v3_climatica_app/data/db/entities/assessment_entity.dart';
import 'package:v3_climatica_app/data/db/entities/question_entity.dart';

class AssessmentRepository {
  final AssessmentDao _dao;

  AssessmentRepository(this._dao);

  Future<AssessmentEntity?> getById(int id) {
    return _dao.getById(id);
  }

  Future<List<AssessmentEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncAssessment(List<AssessmentEntity> list) async {
    return _dao.syncAssessment(list);
  }

  Future<List<QuestionEntity>> getAllQuestionsByAssessmentId(int assessmentId) {
    return _dao.getAllQuestionsByAssessmentId(assessmentId);
  }
}
