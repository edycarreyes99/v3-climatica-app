import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/domain/models/answer_model.dart';
import 'package:v3_climatica_app/domain/models/question_model.dart';
import 'package:v3_climatica_app/domain/models/submission_model.dart';
import 'package:v3_climatica_app/domain/services/assessment_service.dart';
import 'package:v3_climatica_app/domain/services/submission_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum AssessmentStatusEnum { idle, loading, loaded, error }

class AssessmentProvider extends ChangeNotifier {
  final _assessmentService = locator<AssessmentService>();
  final _submissionService = locator<SubmissionService>();

  AssessmentStatusEnum _status = AssessmentStatusEnum.idle;
  AssessmentStatusEnum get status => _status;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  int _assessmentId = 0;

  List<QuestionModel> _questions = [];
  List<QuestionModel> get questions => _questions;

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  final Map<int, AnswerModel> _answersMap = {};
  List<AnswerModel> get answers => _answersMap.values.toList();

  QuestionModel? get currentQuestion =>
      _questions.isNotEmpty && _currentIndex < _questions.length
      ? _questions[_currentIndex]
      : null;

  bool get isLastQuestion => _currentIndex == _questions.length - 1;
  bool get hasQuestions => _questions.isNotEmpty;

  Future<void> loadQuestions(int assessmentId) async {
    _assessmentId = assessmentId;
    _status = AssessmentStatusEnum.loading;
    _currentIndex = 0;
    _answersMap.clear();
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
    _answersMap[answer.questionId] = answer;
    notifyListeners();
  }

  void removeCurrentAnswer() {
    if (_currentIndex < _questions.length) {
      _answersMap.remove(_questions[_currentIndex].questionId);
      notifyListeners();
    }
  }

  void nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      _currentIndex++;
      notifyListeners();
    }
  }

  void previousQuestion() {
    removeCurrentAnswer();

    if (_currentIndex > 0) {
      _currentIndex--;
    }
    notifyListeners();
  }

  Future<SubmissionModel?> finalizeAssessment() async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final result = await _submissionService.insertSubmission(
        assessmentId: _assessmentId,
        answers: answers,
      );
      return result;
    } catch (e) {
      locator<NotificationService>().showSystemError();
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
