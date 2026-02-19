class SowingCalendarInsertDto {
  final int farmId;
  final int cropId;
  final String sowingDate;

  SowingCalendarInsertDto({
    required this.farmId,
    required this.cropId,
    required this.sowingDate,
  });

  Map<String, dynamic> toJson() => {
        "farmId": farmId,
        "cropId": cropId,
        "sowingDate": sowingDate,
      };
}
