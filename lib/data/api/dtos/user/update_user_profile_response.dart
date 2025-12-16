class UpdateUserProfileResponse {
  final bool success;
  final bool? data;
  final int? errorCode;

  UpdateUserProfileResponse({required this.success, this.data, this.errorCode});

  factory UpdateUserProfileResponse.fromJson(Map<String, dynamic> json) =>
      UpdateUserProfileResponse(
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
