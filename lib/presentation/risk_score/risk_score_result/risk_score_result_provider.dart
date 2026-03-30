import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/domain/enum/risk_score_risk_levels_enum.dart';
import 'package:v3_climatica_app/data/api/dtos/risk_score/get_risk_score_item_response.dart';
import 'package:v3_climatica_app/domain/enum/risk_socre_co2_classification_enum.dart';
import 'package:v3_climatica_app/domain/services/risk_score_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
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

  bool get hasAlternativeCrops =>
      _riskScoreResult?.data?.riskAnalysisSmartCropAlternatives != null &&
      _riskScoreResult!.data!.riskAnalysisSmartCropAlternatives.isNotEmpty;

  bool get hasHarvestProjection =>
      _riskScoreResult?.data?.riskAnalysisHarvestProjectionMessages != null &&
      _riskScoreResult!.data!.riskAnalysisHarvestProjectionMessages.isNotEmpty;

  String get harvestProjectionValue {
    final message = _riskScoreResult
        ?.data?.riskAnalysisHarvestProjectionMessages.first.message;
    if (message == null) return '';
    final parts = message.split(':');
    if (parts.length < 2) return '';
    return parts[1].trim().replaceAll('.', '');
  }

  String get co2ClassificationImage {
    if (_riskScoreResult?.data == null) return AppSvg.co2Neutral;
    RiskScoreCo2ClassificationEnum cO2classification =
        RiskScoreCo2ClassificationEnum.fromValue(
      _riskScoreResult!.data!.dataCO2.classificationCO2,
    );

    switch (cO2classification) {
      case RiskScoreCo2ClassificationEnum.error:
        return AppSvg.co2Neutral;
      case RiskScoreCo2ClassificationEnum.neutral:
        return AppSvg.co2Neutral;
      case RiskScoreCo2ClassificationEnum.capture:
        return AppSvg.co2Capture;
      case RiskScoreCo2ClassificationEnum.emission:
        return AppSvg.co2Emission;
    }
  }

  String getAgroclimaticRiskInfoMessage(AppLocalizations l10n) {
    switch (_riskLevel) {
      case RiskScoreRiskLevelsEnum.low:
        return l10n.riskScoreLowRisk;
      case RiskScoreRiskLevelsEnum.medium:
        return l10n.riskScoreMiddleRisk;
      case RiskScoreRiskLevelsEnum.high:
        return l10n.riskScoreHighRisk;
    }
  }

  String getAgroclimaticRiskLabel(AppLocalizations l10n) {
    switch (_riskLevel) {
      case RiskScoreRiskLevelsEnum.low:
        return l10n.riskScoreLowRiskLabelImage;
      case RiskScoreRiskLevelsEnum.medium:
        return l10n.riskScoreMediumRiskLabelImage;
      case RiskScoreRiskLevelsEnum.high:
        return l10n.riskScoreHighRiskLabelImage;
    }
  }

  String getAgroclimaticRiskTitle(AppLocalizations l10n) {
    switch (_riskLevel) {
      case RiskScoreRiskLevelsEnum.low:
        return l10n.riskScoreResultLowRiskTitle;
      case RiskScoreRiskLevelsEnum.medium:
        return l10n.riskScoreResultMiddleRiskTitle;
      case RiskScoreRiskLevelsEnum.high:
        return l10n.riskScoreResultHighRiskTitle;
    }
  }

  String getAgroclimaticRiskMessage(AppLocalizations l10n) {
    switch (_riskLevel) {
      case RiskScoreRiskLevelsEnum.low:
        return l10n.riskScoreResultLowRiskMessage;
      case RiskScoreRiskLevelsEnum.medium:
        return l10n.riskScoreResultMiddleRiskMessage;
      case RiskScoreRiskLevelsEnum.high:
        return l10n.riskScoreResultHighRiskMessage;
    }
  }

  String getCo2ClassificationTitle(AppLocalizations l10n) {
    if (_riskScoreResult?.data == null) return '';
    RiskScoreCo2ClassificationEnum cO2classification =
        RiskScoreCo2ClassificationEnum.fromValue(
      _riskScoreResult!.data!.dataCO2.classificationCO2,
    );

    switch (cO2classification) {
      case RiskScoreCo2ClassificationEnum.error:
        return l10n.riskScoreCO2Neutral;
      case RiskScoreCo2ClassificationEnum.neutral:
        return l10n.riskScoreCO2Neutral;
      case RiskScoreCo2ClassificationEnum.capture:
        return l10n.riskScoreCO2Capture;
      case RiskScoreCo2ClassificationEnum.emission:
        return l10n.riskScoreCO2Emission;
    }
  }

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
        _status = RiskScoreResultStatusEnum.error;
      }
    } catch (e) {
      _status = RiskScoreResultStatusEnum.error;
    } finally {
      _cancelToken = null;
      notifyListeners();
    }
  }

  String getAgroclimaticRiskImage() {
    switch (_riskLevel) {
      case RiskScoreRiskLevelsEnum.low:
        return AppSvg.riskScoreLowRiskLevel;
      case RiskScoreRiskLevelsEnum.medium:
        return AppSvg.riskScoreMediumRiskLevel;
      case RiskScoreRiskLevelsEnum.high:
        return AppSvg.riskScoreHighRiskLevel;
    }
  }
}
