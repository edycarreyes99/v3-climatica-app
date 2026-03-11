import 'package:v3_climatica_app/data/db/repositories/question_type_repository.dart';
import 'package:v3_climatica_app/domain/models/question_type_model.dart';

class QuestionTypeService {
  final QuestionTypeRepository questionTypeRepository;

  QuestionTypeService({required this.questionTypeRepository});

  Future<List<QuestionTypeModel>> loadQuestionTypes() async {
    final entities = await questionTypeRepository.getAll();
    return entities
        .map(
          (e) =>
              QuestionTypeModel(questionTypeId: e.questionTypeId, name: e.name),
        )
        .toList();
  }
}
