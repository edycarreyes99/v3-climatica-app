import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/api/controllers/user_livestock_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user_livestock/user_livestock_sync_response.dart';
import 'package:v3_climatica_app/data/db/entities/user_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_livestock_repository.dart';
import 'package:v3_climatica_app/domain/models/user_livestock_model.dart';

class UserLivestockProvider extends ChangeNotifier {
  final UserLivestockRepository repository;
  final UserLivestockController controller;

  UserLivestockProvider({required this.repository, required this.controller});

  List<UserLivestockModel> _userLivestocks = [];
  List<UserLivestockModel> get userLivestock => _userLivestocks;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> syncUserLivestocks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final UserLivestockSyncResponse response = await controller
          .syncUserLivestock();

      final List<UserLivestockEntity> entities = response.data.map((dto) {
        return UserLivestockEntity(
          userId: dto.userId,
          livestockId: dto.livestockId,
          status: dto.status,
        );
      }).toList();

      await repository.syncUserLivestock(entities);
    } catch (e) {
      _errorMessage = '$e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUserLivestocks() async {
    _isLoading = true;
    notifyListeners();

    try {
      final entities = await repository.getAll();
      _userLivestocks = entities
          .map(
            (e) => UserLivestockModel(
              userId: e.userId,
              livestockId: e.livestockId,
              status: e.status,
            ),
          )
          .toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateUserLivestocks(List<int> livestockIds) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.updateUserLivestock(livestockIds);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
