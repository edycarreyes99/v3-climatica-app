import 'package:v3_climatica_app/data/api/controllers/soil_descriptor_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/soil_descriptor/soil_descriptor_get_soil_description_response.dart';

class SoilDescriptorService {
  final SoilDescriptorController _controller;

  SoilDescriptorService(this._controller);

  Future<SoilDescriptorGetSoilDescriptionResponse> getSoilDescription({
    int? farmId,
    int? locationId,
  }) async {
    return await _controller.getSoilDescription(
      farmId: farmId,
      locationId: locationId,
    );
  }
}
