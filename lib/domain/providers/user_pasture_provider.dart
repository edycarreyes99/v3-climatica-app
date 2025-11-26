import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_repository.dart';
import 'package:v3_climatica_app/domain/models/user_pasture_model.dart';

class UserPastureProvider extends ChangeNotifier {
  final UserPastureRepository repository;

  UserPastureProvider({required this.repository});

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
      await repository.syncUserPastures();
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
