class SowingCalendarInsertDto {
  final int farmId;
  final int cropId;
  final String sowingDate;
  final int? cropAge;

  SowingCalendarInsertDto({
    required this.farmId,
    required this.cropId,
    required this.sowingDate,
    this.cropAge,
  });

  Map<String, dynamic> toJson() => {
        "farmId": farmId,
        "cropId": cropId,
        "sowingDate": sowingDate,
        "cropAge": cropAge,
      };
}
