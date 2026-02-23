class SowingCalendarInsertResponse {
  final bool success;
  final int? data;
  final int? errorCode;

  SowingCalendarInsertResponse({
    required this.success,
    this.data,
    this.errorCode,
  });

  factory SowingCalendarInsertResponse.fromJson(Map<String, dynamic> json) =>
      SowingCalendarInsertResponse(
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
