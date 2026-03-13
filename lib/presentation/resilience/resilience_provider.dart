import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/entities/submission_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/submission_repository.dart';
import 'package:v3_climatica_app/domain/models/assessment_model.dart';
import 'package:v3_climatica_app/domain/models/resilience_level_model.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/domain/services/assessment_service.dart';
import 'package:v3_climatica_app/domain/services/resilience_level_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum ResilienceStateEnum { idle, loading, loaded, error }

class ResilienceProvider extends ChangeNotifier {
  final _userService = locator<UserService>();
  final _resilienceLevelService = locator<ResilienceLevelService>();
  final _assessmentService = locator<AssessmentService>();
  final _submissionRepository = locator<SubmissionRepository>();

  ResilienceStateEnum _status = ResilienceStateEnum.idle;
  ResilienceStateEnum get status => _status;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  ResilienceLevelModel? _currentResilienceLevel;
  ResilienceLevelModel? get currentResilienceLevel => _currentResilienceLevel;

  List<AssessmentModel> _assessments = [];
  List<AssessmentModel> get assessments => _assessments;

  final Map<int, SubmissionEntity?> _latestSubmissions = {};
  Map<int, SubmissionEntity?> get latestSubmissions => _latestSubmissions;

  bool _isFetching = false;

  Future<void> fetchInitialData({bool showLoading = true}) async {
    if (_isFetching) return;
    _isFetching = true;

    if (showLoading) {
      _status = ResilienceStateEnum.loading;
      notifyListeners();
    }

    try {
      final results = await Future.wait([
        _userService.getUser(),
        _assessmentService.loadAssessments(),
      ]);

      _currentUser = results[0] as UserModel?;
      _assessments = results[1] as List<AssessmentModel>;

      // Fetch all latest submissions in parallel
      final submissionResults = await Future.wait(
        _assessments.map(
          (a) => _submissionRepository.getLastSubmission(a.assessmentId),
        ),
      );

      for (int i = 0; i < _assessments.length; i++) {
        _latestSubmissions[_assessments[i].assessmentId] = submissionResults[i];
      }

      if (_currentUser != null) {
        _currentResilienceLevel = await _resilienceLevelService
            .getResilienceLevelById(_currentUser!.resilienceLevelId);
      } else {
        _currentResilienceLevel = null;
      }

      _status = ResilienceStateEnum.loaded;
    } catch (_) {
      _status = ResilienceStateEnum.error;
    } finally {
      _isFetching = false;
      notifyListeners();
    }
  }
}
