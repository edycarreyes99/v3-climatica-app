class FarmInsertResponse {
  final bool success;
  final int? data;
  final int? errorCode;

  FarmInsertResponse({required this.success, this.data, this.errorCode});

  factory FarmInsertResponse.fromJson(Map<String, dynamic> json) =>
      FarmInsertResponse(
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
