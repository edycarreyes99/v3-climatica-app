import 'package:v3_climatica_app/data/api/controllers/sowing_date_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/sowing_date/sowing_date_get_sowing_dates_response.dart';

class SowingDateService {
  final SowingDateController _controller;

  SowingDateService(this._controller);

  Future<SowingDateGetSowingDatesResponse> getSowingDates({
    required int farmId,
    required int cropId,
    required int cropVarietyId,
  }) async {
    return await _controller.getSowingDates(
      farmId: farmId,
      cropId: cropId,
      cropVarietyId: cropVarietyId,
    );
  }
}
