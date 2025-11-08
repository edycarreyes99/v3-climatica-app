import 'package:v3_climatica_app/domain/models/session_model.dart';

class VerifyOtpResponse {
  final bool success;
  final SessionModel? data;
  final int? errorCode;

  VerifyOtpResponse({
    required this.success,
    this.data,
    this.errorCode,
  });

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    return VerifyOtpResponse(
      success: json['success'] ?? false,
      data: json['data'] != null ? SessionModel.fromJson(json['data']) : null,
      errorCode: json['errorCode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data?.toJson(),
      'errorCode': errorCode,
    };
  }
}
