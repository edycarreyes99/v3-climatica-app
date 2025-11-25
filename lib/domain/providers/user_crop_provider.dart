import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/api/controllers/user_crop_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user_crop/user_crop_sync_response.dart';
import 'package:v3_climatica_app/data/db/entities/user_crop_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_repository.dart';
import 'package:v3_climatica_app/domain/models/user_crop_model.dart';

class UserCropProvider extends ChangeNotifier {
  final UserCropRepository repository;
  final UserCropController controller;

  UserCropProvider({required this.repository, required this.controller});

  List<UserCropModel> _userCrops = [];
  List<UserCropModel> get userCrop => _userCrops;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> syncUserCrops() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {

      
      final UserCropSyncResponse response = await controller.syncUserCrop();

      final List<UserCropEntity> entities = response.data.map((dto) {
        return UserCropEntity(
          userId: dto.userId,
          cropId: dto.cropId,
          status: dto.status,
        );
      }).toList();

      await repository.syncUserCrop(entities);
    } catch (e) {
      _errorMessage = '$e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUserCrops() async {
    _isLoading = true;
    notifyListeners();

    try {
      final entities = await repository.getAll();
      _userCrops = entities
          .map(
            (e) => UserCropModel(
              userId: e.userId,
              cropId: e.cropId,
              status: e.status,
            ),
          )
          .toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateUserCrops(List<int> cropIds) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
       await repository.updateUserCrop(cropIds);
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
