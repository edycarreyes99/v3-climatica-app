
import 'package:v3_climatica_app/data/api/dtos/category/category_sync_response.dart';
import 'package:v3_climatica_app/data/api/services/category_service.dart';

class CategoryController {
  final CategoryService api;

  CategoryController({required this.api});

  Future<CategorySyncResponse> syncAll() async {
    try {
      final result = await api.syncAll();
      return result;
    } catch (e) {
      // Aquí puedes manejar el error más detalladamente si quieres
      rethrow;
    }
  }
}
