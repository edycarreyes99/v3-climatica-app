import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_repository.dart';
import 'package:v3_climatica_app/domain/models/user_crop_model.dart';

class UserCropProvider extends ChangeNotifier {
  final UserCropRepository repository;

  UserCropProvider({required this.repository});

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
      await repository.syncUserCrops();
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
