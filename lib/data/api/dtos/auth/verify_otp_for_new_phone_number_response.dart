class VerifyOtpForNewPhoneNumberResponse {
  final bool success;
  final bool? data;
  final int? errorCode;

  VerifyOtpForNewPhoneNumberResponse({
    required this.success,
    this.data,
    this.errorCode,
  });

  factory VerifyOtpForNewPhoneNumberResponse.fromJson(Map<String, dynamic> json) {
    return VerifyOtpForNewPhoneNumberResponse(
      success: json['success'] ?? false,
      data: json['data'] is bool ? json['data'] : null,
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
