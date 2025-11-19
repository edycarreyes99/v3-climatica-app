import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/livestock/livestock_sync_response.dart';

class LivestockService {
  final Dio dio;

  LivestockService({required this.dio});

  Future<LivestockSyncResponse> syncLivestock() async {
    try {
      final response = await dio.get(
        '/livestock/syncLivestock/',
        options: Options(headers: {'Accept': 'application/json'}),
      );

      return LivestockSyncResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Livestock sync failed (HTTP $status): ${e.message}');
    } catch (e) {
      throw Exception('Livestock parsing failed: $e');
    }
  }
}
