class UpdatePhoneNumberItemResponse {
  final bool success;
  final bool data;
  final int? errorCode;

  UpdatePhoneNumberItemResponse({
    required this.success,
    required this.data,
    this.errorCode,
  });

  factory UpdatePhoneNumberItemResponse.fromJson(Map<String, dynamic> json) {
    return UpdatePhoneNumberItemResponse(
      success: json['success'] ?? false,
      data: json['data'] ?? false,
      errorCode: json['errorCode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data,
      'errorCode': errorCode,
    };
  }
}
