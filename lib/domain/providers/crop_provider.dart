import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_repository.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';

class CropProvider extends ChangeNotifier {
  final CropRepository repository;

  CropProvider({required this.repository});

  List<CropModel> _crops = [];
  List<CropModel> get crops => _crops;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> syncCrops() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.syncCrops();
    } catch (e) {
      _errorMessage = '$e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCrops() async {
    _isLoading = true;
    notifyListeners();

    try {
      final entities = await repository.getAll();
      _crops = entities
          .map(
            (e) => CropModel(
              cropId: e.cropId,
              name: e.name,
              imageUrl: e.imageUrl,
              status: e.status,
            ),
          )
          .toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _crops = [];
    notifyListeners();
  }
}
