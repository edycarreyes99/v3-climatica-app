import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/category/category_sync_response.dart';

class CategoryService {
  final Dio dio;

  CategoryService({required this.dio});

  Future<CategorySyncResponse> syncAll() async {
    try {
      final response = await dio.post('/category/syncAll');

      return CategorySyncResponse.fromJson(response.data);

    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Sync failed (HTTP $status): ${e.message}');
    } catch (e) {
      throw Exception('Parsing failed: $e');
    }
  }
}