import 'package:v3_climatica_app/domain/models/session_model.dart';

class GetSessionResponse {
  final bool success;
  final SessionModel? data;

  GetSessionResponse({required this.success, this.data});

  factory GetSessionResponse.fromJson(Map<String, dynamic> json) {
    return GetSessionResponse(
      success: json['success'] ?? false,
      data: json['data'] != null ? SessionModel.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'data': data?.toJson()};
  }
}
