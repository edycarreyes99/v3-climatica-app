import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_repository.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';

class PastureProvider extends ChangeNotifier {
  final PastureRepository repository;

  PastureProvider({required this.repository});

  List<PastureModel> _pastures = [];
  List<PastureModel> get pastures => _pastures;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> syncPasture() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.syncPasture();
    } catch (e) {
      _errorMessage = '$e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPasture() async {
    _isLoading = true;
    notifyListeners();

    try {
      final entities = await repository.getAll();
      _pastures = entities
          .map(
            (e) => PastureModel(
              pastureId: e.pastureId,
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
    _pastures = [];
    notifyListeners();
  }
}
