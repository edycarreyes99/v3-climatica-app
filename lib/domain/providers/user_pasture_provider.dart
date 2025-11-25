import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/api/controllers/user_pasture_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user_pasture/user_pasture_sync_response.dart';
import 'package:v3_climatica_app/data/db/entities/user_pasture_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_repository.dart';
import 'package:v3_climatica_app/domain/models/user_pasture_model.dart';

class UserPastureProvider extends ChangeNotifier {
  final UserPastureRepository repository;
  final UserPastureController controller;

  UserPastureProvider({required this.repository, required this.controller});

  List<UserPastureModel> _userPastures = [];
  List<UserPastureModel> get userPasture => _userPastures;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> syncUserPastures() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final UserPastureSyncResponse response = await controller
          .syncUserPasture();

      final List<UserPastureEntity> entities = response.data.map((dto) {
        return UserPastureEntity(
          userId: dto.userId,
          pastureId: dto.pastureId,
          status: dto.status,
        );
      }).toList();

      await repository.syncUserPasture(entities);
    } catch (e) {
      _errorMessage = '$e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUserPastures() async {
    _isLoading = true;
    notifyListeners();

    try {
      final entities = await repository.getAll();
      _userPastures = entities
          .map(
            (e) => UserPastureModel(
              userId: e.userId,
              pastureId: e.pastureId,
              status: e.status,
            ),
          )
          .toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateUserPastures(List<int> pastureIds) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await repository.updateUserPasture(pastureIds);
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
