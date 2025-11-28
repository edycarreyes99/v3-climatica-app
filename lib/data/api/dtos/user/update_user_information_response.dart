class UpdateInformationResponse {
  final bool success;
  final bool? data;
  final int? errorCode;

  UpdateInformationResponse({required this.success, this.data, this.errorCode});

  factory UpdateInformationResponse.fromJson(Map<String, dynamic> json) =>
      UpdateInformationResponse(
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
