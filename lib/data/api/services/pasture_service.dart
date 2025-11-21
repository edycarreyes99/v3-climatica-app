import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/pasture/pasture_sync_response.dart';

class PastureService {
  final Dio dio;

  PastureService({required this.dio});

  Future<PastureSyncResponse> syncPasture() async {
    try {
      final response = await dio.get(
        '/pasture/syncPasture/',
        options: Options(headers: {'Accept': 'application/json'}),
      );

      return PastureSyncResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Pasture sync failed (HTTP $status): ${e.message}');
    } catch (e) {
      throw Exception('Pasture parsing failed: $e');
    }
  }
}
