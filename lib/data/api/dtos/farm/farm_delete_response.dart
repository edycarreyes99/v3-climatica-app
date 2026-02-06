class FarmDeleteResponse {
  final bool success;
  final bool? data;
  final int? errorCode;

  FarmDeleteResponse({required this.success, this.data, this.errorCode});

  factory FarmDeleteResponse.fromJson(Map<String, dynamic> json) =>
      FarmDeleteResponse(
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
