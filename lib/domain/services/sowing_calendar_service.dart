import 'package:v3_climatica_app/data/db/repositories/sowing_calendar_repository.dart';
import 'package:v3_climatica_app/domain/models/sowing_calendar_model.dart';

class SowingCalendarService {
  final SowingCalendarRepository repository;

  SowingCalendarService({required this.repository});

  Future<List<SowingCalendarModel>> getAll() async {
    final entities = await repository.getAll();
    return entities
        .map(
          (e) => SowingCalendarModel(
            sowingCalendarId: e.sowingCalendarId,
            farmId: e.farmId,
            cropId: e.cropId,
            sowingDate: e.sowingDate,
          ),
        )
        .toList();
  }
}
