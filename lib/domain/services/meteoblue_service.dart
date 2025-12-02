import 'package:v3_climatica_app/data/api/controllers/meteoblue_controller.dart';

class MeteoblueService {
  final MeteoblueController meteoblueController;

  MeteoblueService({required this.meteoblueController});

  Future<String> getWidgetHtml({
    required double lat,
    required double lng,
  }) async {
    return meteoblueController.getSecureMapHTML(lat: lat, lng: lng);
  }
}
