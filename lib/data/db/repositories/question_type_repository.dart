import 'package:v3_climatica_app/data/db/dao/question_type_dao.dart';
import 'package:v3_climatica_app/data/db/entities/question_type_entity.dart';

class QuestionTypeRepository {
  final QuestionTypeDao _dao;

  QuestionTypeRepository(this._dao);

  Future<QuestionTypeEntity?> getById(int id) {
    return _dao.getById(id);
  }

  Future<List<QuestionTypeEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncQuestionType(List<QuestionTypeEntity> list) async {
    return _dao.syncQuestionType(list);
  }
}
