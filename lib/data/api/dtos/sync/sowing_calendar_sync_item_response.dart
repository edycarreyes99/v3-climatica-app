class SowingCalendarSyncItemResponse {
  final int sowingCalendarId;
  final int farmId;
  final int cropId;
  final String sowingDate;

  SowingCalendarSyncItemResponse({
    required this.sowingCalendarId,
    required this.farmId,
    required this.cropId,
    required this.sowingDate,
  });

  factory SowingCalendarSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return SowingCalendarSyncItemResponse(
      sowingCalendarId: json['sowingCalendarId'] ?? 0,
      farmId: json['farmId'] ?? 0,
      cropId: json['cropId'] ?? 0,
      sowingDate: json['sowingDate'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sowingCalendarId': sowingCalendarId,
      'farmId': farmId,
      'cropId': cropId,
      'sowingDate': sowingDate,
    };
  }
}
