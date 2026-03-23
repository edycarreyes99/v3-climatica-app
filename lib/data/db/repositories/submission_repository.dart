import 'package:v3_climatica_app/data/db/dao/submission_dao.dart';
import 'package:v3_climatica_app/data/db/entities/submission_entity.dart';

class SubmissionRepository {
  final SubmissionDao _dao;

  SubmissionRepository(this._dao);

  Future<SubmissionEntity?> getById(int id) {
    return _dao.getById(id);
  }

  Future<void> insert(SubmissionEntity entity) {
    return _dao.insert(entity);
  }

  Future<List<SubmissionEntity>> getAllByUserId(int userId) {
    return _dao.getAllByUserId(userId);
  }

  Future<List<SubmissionEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncSubmissions(List<SubmissionEntity> list) async {
    return _dao.syncSubmissions(list);
  }

  Future<SubmissionEntity?> getLastSubmission(int assessmentId) {
    return _dao.getLastByAssessmentId(assessmentId);
  }
}
