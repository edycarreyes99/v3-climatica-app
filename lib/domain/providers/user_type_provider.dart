import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/core/enums/table_info_enum.dart';
import 'package:v3_climatica_app/data/api/controllers/user_type_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user_type/user_types_response.dart';
import 'package:v3_climatica_app/data/db/entities/user_type_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_type_repository.dart';
import 'package:v3_climatica_app/domain/helpers/translation_helper.dart';
import 'package:v3_climatica_app/domain/models/user_type_model.dart';

class UserTypeProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final UserTypeRepository userTypeRepository;
  final UserTypeController userTypeController;

  List<UserTypeModel> _userTypeList = [];
  List<UserTypeModel> get userTypeList => _userTypeList;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  UserTypeProvider({
    required this.userTypeRepository,
    required this.userTypeController,
  });

  Future<void> syncUserTypes() async {
    try {
      final response = await userTypeController.syncUserType();

      if (response.data == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }
      final userTypeItems = response.data!.userTypeList;
      final translations = response.data!.translationList;

      final userTypesJson = userTypeItems.map((e) => e.toJson()).toList();

      final translationList = applyTranslationToData(
        tableId: TableInfoEnum.userType.value,
        primaryKey: 'UserTypeId',
        data: userTypesJson,
        translations: translations,
      );

      final translatedItems = translationList
          .map((e) => UserTypeItemResponse.fromJson(e))
          .toList();

      final entities = translatedItems.map((dto) {
        return UserTypeEntity(
          userTypeId: dto.userTypeId,
          name: dto.name,
          description: dto.description,
          imageUrl: dto.imageUrl,
          status: dto.status,
        );
      }).toList();

      await userTypeRepository.syncUserType(entities);

      _userTypeList = entities.map((userType) {
        return UserTypeModel(
          userTypeId: userType.userTypeId,
          name: userType.name,
          description: userType.description,
          imageUrl: userType.imageUrl,
          status: userType.status,
        );
      }).toList();
    } catch (e) {
      rethrow;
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
