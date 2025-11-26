import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/data/db/repositories/user_type_repository.dart';
import 'package:v3_climatica_app/domain/models/user_type_model.dart';

class UserTypeProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final UserTypeRepository userTypeRepository;

  List<UserTypeModel> _userTypeList = [];
  List<UserTypeModel> get userTypeList => _userTypeList;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  UserTypeProvider({required this.userTypeRepository});

  Future<void> syncUserTypes() async {
    _isLoading = true;
    notifyListeners();

    try {
      await userTypeRepository.syncUserTypes();

      final entities = await userTypeRepository.getAll();

      _userTypeList = entities
          .map(
            (e) => UserTypeModel(
              userTypeId: e.userTypeId,
              name: e.name,
              description: e.description,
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

  Future<void> loadUserTypes() async {
    _isLoading = true;
    notifyListeners();

    try {
      final entities = await userTypeRepository.getAll();

      _userTypeList = entities
          .map(
            (e) => UserTypeModel(
              userTypeId: e.userTypeId,
              name: e.name,
              description: e.description,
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
}
