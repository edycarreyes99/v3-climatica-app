class UpdateUserInterestResponse {
  final bool success;
  final bool? data;
  final int? errorCode;

  UpdateUserInterestResponse({required this.success, this.data, this.errorCode});

  factory UpdateUserInterestResponse.fromJson(Map<String, dynamic> json) =>
      UpdateUserInterestResponse(
        success: json["success"] ?? false,
        data: json["data"] ?? false,
        errorCode: json["errorCode"],
      );

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data ?? false,
    'errorCode': errorCode,
  };
}
