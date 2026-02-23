import 'package:floor/floor.dart';

@Entity(tableName: 'SowingCalendar')
class SowingCalendarEntity {
  @primaryKey
  final int sowingCalendarId;
  final int farmId;
  final int cropId;
  final String sowingDate;
  final String registrationDate;
  final int? cropAge;

  SowingCalendarEntity({
    required this.sowingCalendarId,
    required this.farmId,
    required this.cropId,
    required this.sowingDate,
    required this.registrationDate,
    this.cropAge,
  });
}
