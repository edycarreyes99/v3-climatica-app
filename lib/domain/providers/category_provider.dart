 
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/repositories/category_repository.dart';
import 'package:v3_climatica_app/domain/models/category/category_model.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryRepository repository;

  CategoryProvider({required this.repository});

  List<CategoryModel> _categories = [];
  List<CategoryModel> get categories => _categories;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadOptions() async {
    _isLoading = true;
    notifyListeners();

    try {
      final entities = await repository.getAll();
      _categories = entities
          .map((e) => CategoryModel(categoryId: e.categoryId, name: e.name))
          .toList();
    } catch (e) {
      _categories = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
