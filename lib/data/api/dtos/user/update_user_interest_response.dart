import 'package:v3_climatica_app/data/api/dtos/achievement/register_event_response.dart';

class UpdateUserInterestResponse {
  final bool success;
  final RegisterEventDataResponse? data;
  final int? errorCode;

  UpdateUserInterestResponse({
    required this.success,
    this.data,
    this.errorCode,
  });

  factory UpdateUserInterestResponse.fromJson(Map<String, dynamic> json) =>
      UpdateUserInterestResponse(
        success: json["success"] ?? false,
        data: json['data'] != null
            ? RegisterEventDataResponse.fromJson(json['data'])
            : null,
        errorCode: json["errorCode"],
      );

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data?.toJson(),
    'errorCode': errorCode,
  };
}
