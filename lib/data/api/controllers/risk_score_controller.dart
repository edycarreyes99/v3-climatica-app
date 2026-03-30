import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:v3_climatica_app/data/api/dtos/risk_score/get_risk_score_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/risk_score/risk_score_request_dto.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/data/api/auth_interceptor.dart';

class RiskScoreController {
  final AuthPreferences authPreferences;
  late final Dio _dio;

  RiskScoreController({required this.authPreferences}) {
    final baseUrl = dotenv.env['BASE_URL'] ?? 'http://localhost:3000';
    
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(minutes: 3),
        sendTimeout: const Duration(minutes: 3),
      ),
    );

    _dio.interceptors.add(AuthInterceptor(authPreferences));
  }

  Future<GetRiskScoreItemResponse> getRiskScore(
    RiskScoreRequestDto request, {
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.post(
        '/riskScore/getRiskScore',
        data: request.toJson(),
        cancelToken: cancelToken,
      );

      return GetRiskScoreItemResponse.fromJson(response.data);
    } on DioException catch (error) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        throw Exception("Request timed out. Please try again.");
      }
      final status = error.response?.statusCode;
      throw Exception(
          "Failed to get risk score (HTTP $status): ${error.message}");
    } catch (error) {
      throw Exception("An unexpected error occurred: $error");
    }
  }
}
