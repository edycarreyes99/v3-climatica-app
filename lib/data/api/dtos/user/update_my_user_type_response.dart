class UpdateMyUserTypeResponse {
  final bool success;
  final bool? data;
  final int? errorCode;

  UpdateMyUserTypeResponse({required this.success, this.data, this.errorCode});

  factory UpdateMyUserTypeResponse.fromJson(Map<String, dynamic> json) =>
      UpdateMyUserTypeResponse(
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
