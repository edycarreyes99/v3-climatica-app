 
import 'package:v3_climatica_app/data/db/dao/category_dao.dart';
import 'package:v3_climatica_app/data/db/entities/category_entity.dart';

class CategoryRepository {
  final CategoryDao _dao;

  CategoryRepository(this._dao);

  Future<List<CategoryEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> replaceAll(List<CategoryEntity> categories) {
    return _dao.replaceAll(categories);
  }
}
