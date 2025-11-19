import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/api/controllers/livestock_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/livestock/livestock_sync_response.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_repository.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';

class LivestockProvider extends ChangeNotifier {
  final LivestockRepository repository;
  final LivestockController controller;

  LivestockProvider({required this.repository, required this.controller});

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
      final LivestockSyncResponse response = await controller.syncLivestock();

      final List<LivestockEntity> entities =
          response.data?.livestockList.map((dto) {
            return LivestockEntity(
              livestockId: dto.livestockId,
              name: dto.name,
              imageUrl: dto.imageUrl,
              status: dto.status,
            );
          }).toList() ??
          [];

      await repository.syncLivestock(entities);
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
