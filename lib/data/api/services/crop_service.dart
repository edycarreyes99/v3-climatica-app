import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/crop/crop_sync_response.dart';

class CropService {
  final Dio dio;

  CropService({required this.dio});

  Future<CropSyncResponse> syncCrop() async {
    try {
      final response = await dio.get(
        '/crop/syncCrop/',
        options: Options(headers: {'Accept': 'application/json'}),
      );

      return CropSyncResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Crop sync failed (HTTP $status): ${e.message}');
    } catch (e) {
      throw Exception('Crop parsing failed: $e');
    }
  }
}
