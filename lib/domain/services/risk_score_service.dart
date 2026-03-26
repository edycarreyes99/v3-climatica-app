import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:v3_climatica_app/data/api/controllers/risk_score_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/risk_score/get_risk_score_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/risk_score/risk_score_request_dto.dart';

class RiskScoreService extends ChangeNotifier {
  final RiskScoreController riskScoreController;

  RiskScoreService({required this.riskScoreController});

  Future<GetRiskScoreItemResponse> fetchInitialData(
    RiskScoreRequestDto request, {
    CancelToken? cancelToken,
  }) async {
    return await riskScoreController.getRiskScore(request, cancelToken: cancelToken);
  }

  Future<GetRiskScoreItemResponse> getRiskScore(
    RiskScoreRequestDto request, {
    CancelToken? cancelToken,
  }) async {
    return await riskScoreController.getRiskScore(request, cancelToken: cancelToken);
  }
}
