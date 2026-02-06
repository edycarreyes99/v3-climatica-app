class FarmUpdateResponse {
  final bool success;
  final bool? data;
  final int? errorCode;

  FarmUpdateResponse({required this.success, this.data, this.errorCode});

  factory FarmUpdateResponse.fromJson(Map<String, dynamic> json) =>
      FarmUpdateResponse(
        success: json["success"] ?? false,
        data: json["data"],
        errorCode: json["errorCode"],
      );

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data,
    'errorCode': errorCode,
  };
}
