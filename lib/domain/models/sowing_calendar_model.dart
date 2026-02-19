class SowingCalendarModel {
  final int sowingCalendarId;
  final int farmId;
  final int cropId;
  final String sowingDate;
  final DateTime createdAt;
  final int? cropAge;

  SowingCalendarModel({
    required this.sowingCalendarId,
    required this.farmId,
    required this.cropId,
    required this.sowingDate,
    required this.createdAt,
    this.cropAge,
  });

  factory SowingCalendarModel.fromJson(Map<String, dynamic> json) {
    return SowingCalendarModel(
      sowingCalendarId: json['sowingCalendarId'] ?? 0,
      farmId: json['farmId'] ?? 0,
      cropId: json['cropId'] ?? 0,
      sowingDate: json['sowingDate'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      cropAge: json['cropAge'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sowingCalendarId': sowingCalendarId,
      'farmId': farmId,
      'cropId': cropId,
      'sowingDate': sowingDate,
      'createdAt': createdAt.toIso8601String(),
      'cropAge': cropAge,
    };
  }
}
