import 'package:v3_climatica_app/data/api/dtos/achievement/register_event_response.dart';

class UpdateUserProfileResponse {
  final bool success;
  final RegisterEventDataResponse? data;
  final int? errorCode;

  UpdateUserProfileResponse({required this.success, this.data, this.errorCode});

  factory UpdateUserProfileResponse.fromJson(Map<String, dynamic> json) =>
      UpdateUserProfileResponse(
        success: json["success"] ?? false,
        data: json['data'] != null
            ? RegisterEventDataResponse.fromJson(json['data'])
            : null,
        errorCode: json["errorCode"],
      );

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data ?? data?.toJson(),
    'errorCode': errorCode,
  };
}
