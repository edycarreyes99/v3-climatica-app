import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/assessment_model.dart';
import 'package:v3_climatica_app/domain/models/resilience_level_model.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/domain/services/assessment_service.dart';
import 'package:v3_climatica_app/domain/services/resilience_level_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum ResilienceStateEnum {
  idle,
  loading,
  loaded,
  error,
}

class ResilienceProvider extends ChangeNotifier {
  final _userService = locator<UserService>();
  final _resilienceLevelService = locator<ResilienceLevelService>();
  final _assessmentService = locator<AssessmentService>();

  ResilienceStateEnum _status = ResilienceStateEnum.idle;
  ResilienceStateEnum get status => _status;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  ResilienceLevelModel? _currentResilienceLevel;
  ResilienceLevelModel? get currentResilienceLevel => _currentResilienceLevel;

  List<AssessmentModel> _assessments = [];
  List<AssessmentModel> get assessments => _assessments;

  Future<void> fetchInitialData() async {
    _status = ResilienceStateEnum.loading;
    notifyListeners();

    try {
      final results = await Future.wait([
        _userService.getUser(),
        _assessmentService.loadAssessments(),
      ]);

      _currentUser = results[0] as UserModel?;
      _assessments = results[1] as List<AssessmentModel>;
      
      if (_currentUser != null) {
        _currentResilienceLevel = await _resilienceLevelService.getResilienceLevelById(_currentUser!.resilienceLevelId);
      } else {
        _currentResilienceLevel = null;
      }

      _status = ResilienceStateEnum.loaded;
    } catch (_) {
      _status = ResilienceStateEnum.error;
    } finally {
      notifyListeners();
    }
  }
}