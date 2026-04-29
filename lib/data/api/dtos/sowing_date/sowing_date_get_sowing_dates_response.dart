class SowingDateGetSowingDatesResponse {
  final bool success;
  final SowingDateData? data;
  final int? errorCode;

  SowingDateGetSowingDatesResponse({
    required this.success,
    this.data,
    this.errorCode,
  });

  factory SowingDateGetSowingDatesResponse.fromJson(Map<String, dynamic> json) {
    return SowingDateGetSowingDatesResponse(
      success: json['success'] ?? false,
      data: json['data'] != null ? SowingDateData.fromJson(json['data']) : null,
      errorCode: json['errorCode'] as int?,
    );
  }
}

class SowingDateData {
  final DateTime start;
  final DateTime end;
  final String message;
  final int priority;

  SowingDateData({
    required this.start,
    required this.end,
    required this.message,
    required this.priority,
  });

  factory SowingDateData.fromJson(Map<String, dynamic> json) {
    return SowingDateData(
      start: DateTime.parse(json['start']),
      end: DateTime.parse(json['end']),
      message: json['message'] as String,
      priority: json['priority'] as int,
    );
  }
}
