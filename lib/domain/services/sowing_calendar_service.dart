import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/sowing_calendar_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/sowing_calendar/sowing_calendar_insert_dto.dart';
import 'package:v3_climatica_app/data/db/entities/sowing_calendar_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/sowing_calendar_repository.dart';
import 'package:v3_climatica_app/domain/models/sowing_calendar_model.dart';

class SowingCalendarService {
  final SowingCalendarRepository repository;
  final SowingCalendarController controller;

  SowingCalendarService({
    required this.repository,
    required this.controller,
  });

  Future<List<SowingCalendarModel>> getAll() async {
    final entities = await repository.getAll();
    return entities
        .map(
          (e) => SowingCalendarModel(
            sowingCalendarId: e.sowingCalendarId,
            farmId: e.farmId,
            cropId: e.cropId,
            sowingDate: e.sowingDate,
            registrationDate: DateTime.parse(e.registrationDate),
            cropAge: e.cropAge,
          ),
        )
        .toList();
  }

  Future<bool> insertSowingCalendar(SowingCalendarModel model) async {
    try {
      if (!await NetworkUtil.hasConnection()) return false;

      final dto = SowingCalendarInsertDto(
        farmId: model.farmId,
        cropId: model.cropId,
        sowingDate: model.sowingDate,
        cropAge: model.cropAge,
      );

      final remoteResponse = await controller.insert(dto);
      if (!remoteResponse.success || remoteResponse.data == null) return false;

      final entity = SowingCalendarEntity(
        sowingCalendarId: remoteResponse.data!,
        farmId: model.farmId,
        cropId: model.cropId,
        sowingDate: model.sowingDate,
        registrationDate: model.registrationDate.toIso8601String(),
        cropAge: model.cropAge,
      );

      await repository.insertSowingCalendar(entity);
      return true;
    } catch (_) {
      return false;
    }
  }
}
