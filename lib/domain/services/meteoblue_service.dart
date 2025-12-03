import 'package:v3_climatica_app/data/api/controllers/meteoblue_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/meteoblue/meteoblue_inventory_response.dart';

class MeteoblueService {
  final MeteoblueController meteoblueController;

  MeteoblueService({required this.meteoblueController});

  Future<MeteoblueInventoryResponse> loadInventory() async {
    final response = await meteoblueController.inventory();
    return response;
  }
}
