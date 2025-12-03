import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/meteoblue/meteoblue_inventory_response.dart';

class MeteoblueController {
  final Dio dio;

  MeteoblueController({required this.dio});

  /// Fetch Meteoblue inventory safely from your backend
  Future<MeteoblueInventoryResponse> inventory() async {
    try {
      final response = await dio.get('/meteoblue/inventory');

      return MeteoblueInventoryResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Inventory fetch failed (HTTP $status): ${e.message}');
    } catch (e) {
      throw Exception('Parsing failed: $e');
    }
  }
}
