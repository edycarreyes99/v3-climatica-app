import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_repository.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';

class LivestockProvider extends ChangeNotifier {
  final LivestockRepository repository;

  LivestockProvider({required this.repository});

  List<LivestockModel> _livestock = [];
  List<LivestockModel> get livestock => _livestock;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Sync livestock from API to local database
  Future<void> syncLivestock() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.syncLivestock();
    } catch (e) {
      _errorMessage = '$e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadLivestock() async {
    _isLoading = true;
    notifyListeners();

    try {
      final entities = await repository.getAll();
      _livestock = entities
          .map(
            (e) => LivestockModel(
              livestockId: e.livestockId,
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
    _livestock = [];
    notifyListeners();
  }
}
