import 'package:v3_climatica_app/data/api/dtos/achievement/register_event_response.dart';

class FarmInsertResponse {
  final bool success;
  final FarmInsertResponseData? data;
  final int? errorCode;

  FarmInsertResponse({required this.success, this.data, this.errorCode});

  factory FarmInsertResponse.fromJson(Map<String, dynamic> json) =>
      FarmInsertResponse(
        success: json["success"] ?? false,
        data: json['data'] != null
            ? FarmInsertResponseData.fromJson(json['data'])
            : null,
        errorCode: json["errorCode"],
      );

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data,
    'errorCode': errorCode,
  };
}

class FarmInsertResponseData {
  final int farmId;
  final RegisterEventDataResponse? registerEvent;

  FarmInsertResponseData({required this.farmId, this.registerEvent});

  factory FarmInsertResponseData.fromJson(Map<String, dynamic> json) =>
      FarmInsertResponseData(
        farmId: json["farmId"] ?? false,
        registerEvent: json['registerEvent'] != null
            ? RegisterEventDataResponse.fromJson(json['registerEvent'])
            : null,
      );

  Map<String, dynamic> toJson() => {
    'farmId': farmId,
    'registerEvent': registerEvent?.toJson(),
  };
}
