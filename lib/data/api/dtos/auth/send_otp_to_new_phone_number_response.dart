class SendOtpToNewPhoneNumberResponse {
  final bool success;
  final bool data;
  final int? errorCode;

  SendOtpToNewPhoneNumberResponse({
    required this.success,
    required this.data,
    this.errorCode,
  });

  factory SendOtpToNewPhoneNumberResponse.fromJson(Map<String, dynamic> json) {
    return SendOtpToNewPhoneNumberResponse(
      success: json['success'] ?? false,
      data: json['data'] ?? false,
      errorCode: json['errorCode'], // Puede ser null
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
