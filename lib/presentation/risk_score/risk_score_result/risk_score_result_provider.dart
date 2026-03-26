import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/enum/risk_score_risk_levels_enum.dart';
import 'package:v3_climatica_app/data/api/dtos/risk_score/get_risk_score_item_response.dart';
import 'package:v3_climatica_app/domain/services/risk_score_service.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/risk_score/risk_score_provider.dart';

enum RiskScoreResultStatusEnum { idle, loading, loaded, error }

class RiskScoreResultProvider extends ChangeNotifier {
  final _riskScoreService = locator<RiskScoreService>();
  CancelToken? _cancelToken;
  
  RiskScoreResultStatusEnum _status = RiskScoreResultStatusEnum.idle;
  RiskScoreResultStatusEnum get status => _status;

  GetRiskScoreItemResponse? _riskScoreResult;
  GetRiskScoreItemResponse? get riskScoreResult => _riskScoreResult;

  int _selectedTabIndex = 0;
  int get selectedTabIndex => _selectedTabIndex;

  RiskScoreRiskLevelsEnum _riskLevel = RiskScoreRiskLevelsEnum.low;
  RiskScoreRiskLevelsEnum get riskLevel => _riskLevel;

  void selectTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void reset() {
    _status = RiskScoreResultStatusEnum.idle;
    _selectedTabIndex = 0;
    _riskScoreResult = null;
    _cancelToken = null;
  }

  void cancel() {
    _cancelToken?.cancel();
    _status = RiskScoreResultStatusEnum.idle;
    notifyListeners();
  }

  Future<void> calculateRiskScore() async {
    _status = RiskScoreResultStatusEnum.loading;
    _cancelToken = CancelToken();
    notifyListeners();

    try {
      final riskScoreProvider = locator<RiskScoreProvider>();
      final requestDto = riskScoreProvider.toRequestDto();
      
      final response = await _riskScoreService.getRiskScore(
        requestDto,
        cancelToken: _cancelToken,
      );
      
      if (response.success == true) {
        _riskScoreResult = response;
        final riskScore = response.data?.riskScore ?? 0;
        
        if (riskScore >= 0 && riskScore <= 4) {
          _riskLevel = RiskScoreRiskLevelsEnum.low;
        } else if (riskScore > 4 && riskScore <= 7) {
          _riskLevel = RiskScoreRiskLevelsEnum.medium;
        } else {
          _riskLevel = RiskScoreRiskLevelsEnum.high;
        }
        _status = RiskScoreResultStatusEnum.loaded;
      } else {
        _status = RiskScoreResultStatusEnum.error;
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        _status = RiskScoreResultStatusEnum.idle;
      } else {
        debugPrint('Error calculating risk score: $e');
        _status = RiskScoreResultStatusEnum.error;
      }
    } catch (e) {
      debugPrint('Error calculating risk score: $e');
      _status = RiskScoreResultStatusEnum.error;
    } finally {
      _cancelToken = null;
      notifyListeners();
    }
  }
}
