import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/api/controllers/pasture_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/pasture/pasture_sync_response.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_repository.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';

class PastureProvider extends ChangeNotifier {
  final PastureRepository repository;
  final PastureController controller;

  PastureProvider({required this.repository, required this.controller});

  List<PastureModel> _pastures = [];
  List<PastureModel> get pastures => _pastures;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Sync pasture data from API to local database
  Future<void> syncPasture() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final PastureSyncResponse response = await controller.syncPasture();

      final List<PastureEntity> entities =
          response.data?.pastureList.map((dto) {
            return PastureEntity(
              pastureId: dto.pastureId,
              name: dto.name,
              imageUrl: dto.imageUrl,
              status: dto.status,
            );
          }).toList() ??
          [];

      await repository.syncPasture(entities);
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
