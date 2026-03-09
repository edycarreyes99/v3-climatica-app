import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/answer_model.dart';
import 'package:v3_climatica_app/domain/models/question_model.dart';
import 'package:v3_climatica_app/domain/services/assessment_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum AssessmentStatusEnum { idle, loading, loaded, error }

class AssessmentProvider extends ChangeNotifier {
  final _assessmentService = locator<AssessmentService>();

  AssessmentStatusEnum _status = AssessmentStatusEnum.idle;
  AssessmentStatusEnum get status => _status;

  List<QuestionModel> _questions = [];
  List<QuestionModel> get questions => _questions;

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  List<AnswerModel> _answers = [];
  List<AnswerModel> get answers => _answers;

  QuestionModel? get currentQuestion =>
      _questions.isNotEmpty && _currentIndex < _questions.length
      ? _questions[_currentIndex]
      : null;

  bool get isLastQuestion => _currentIndex == _questions.length - 1;
  bool get hasQuestions => _questions.isNotEmpty;

  Future<void> loadQuestions(int assessmentId) async {
    _status = AssessmentStatusEnum.loading;
    _currentIndex = 0;
    _answers = [];
    notifyListeners();

    try {
      _questions = await _assessmentService.loadQuestionsByAssessmentId(
        assessmentId,
      );
      _status = AssessmentStatusEnum.loaded;
    } catch (e) {
      _status = AssessmentStatusEnum.error;
    } finally {
      notifyListeners();
    }
  }

  void submitAnswer(AnswerModel answer) {
    _answers.add(answer);
    notifyListeners();
  }

  void nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      _currentIndex++;
      notifyListeners();
    }
  }

  void previousQuestion() {
    if (_answers.isNotEmpty) {
      _answers.removeLast();
    }

    if (_currentIndex > 0) {
      _currentIndex--;
    }
    notifyListeners();
  }
}
