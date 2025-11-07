class SendOtpResponse {
  final bool success;
  final bool data;
  final int? errorCode;

  SendOtpResponse({
    required this.success,
    required this.data,
    this.errorCode,
  });

  factory SendOtpResponse.fromJson(Map<String, dynamic> json) {
    return SendOtpResponse(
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