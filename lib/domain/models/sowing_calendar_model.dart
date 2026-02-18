class SowingCalendarModel {
  final int sowingCalendarId;
  final int farmId;
  final int cropId;
  final String sowingDate;

  SowingCalendarModel({
    required this.sowingCalendarId,
    required this.farmId,
    required this.cropId,
    required this.sowingDate,
  });

  factory SowingCalendarModel.fromJson(Map<String, dynamic> json) {
    return SowingCalendarModel(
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
