import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/core/enums/table_info_enum.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/data/api/controllers/user_type_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user_type/user_types_response.dart';
import 'package:v3_climatica_app/data/db/entities/user_type_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_type_repository.dart';
import 'package:v3_climatica_app/domain/helpers/translation_helper.dart';
import 'package:v3_climatica_app/domain/models/user_type_model.dart';
import 'package:v3_climatica_app/shared_preferences.dart';

class UserTypeProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final UserTypeRepository userTypeRepository;
  final UserTypeController userTypeController;

  List<UserTypeModel> userTypes = [];
  bool isLoading = false;

  UserTypeProvider({
    required this.userTypeRepository,
    required this.userTypeController,
  });

  Future<bool> updateMyUserType({required UserTypeEnum userType}) async {
    final authPrefs = await AuthPreferences.getInstance();
    try {
      isLoading = true;
      notifyListeners();

      final response = await userTypeController.updateMyUserType(
        userType: userType,
      );

      if (response.data == null) {
        isLoading = false;
        notifyListeners();
        return false;
      }

      if (response.errorCode != null) {
        isLoading = false;
        notifyListeners();
        return false;
      }

      if (response.data == true) {
        final userId = authPrefs.getUserId()!;

        await userTypeRepository.updateMyUserType(
          userType: userType,
          userId: userId,
        );
      }

      return response.data ?? false;
    } catch (e) {
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> syncUserTypes() async {
    try {
      final response = await userTypeController.syncUserTypes();

      final userTypeItems = response.data!.userTypesList;
      final translations = response.data!.translationList;

      final userTypesJson = userTypeItems.map((e) => e.toJson()).toList();

      final translationList = applyTranslationToData(
        tableId: TableInfoEnum.userType.value,
        primaryKey: 'UserTypeID',
        data: userTypesJson,
        translations: translations,
      );

      final translatedItems = translationList
          .map((e) => UserTypeItemResponse.fromJson(e))
          .toList();

      final entities = translatedItems.map((dto) {
        return UserTypeEntity(
          userTypeId: UserTypeEnum.fromValue(dto.value.value).value,
          name: dto.type,
          description: dto.description,
          imageUrl: dto.imageUrl,
        );
      }).toList();

      await userTypeRepository.syncUserTypes(entities);

      userTypes = entities.map((userType) {
        return UserTypeModel(
          type: userType.name,
          description: userType.description,
          imageUrl: userType.imageUrl,
          value: UserTypeEnum.fromValue(userType.userTypeId ?? 1),
        );
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> loadUserTypes() async {
    isLoading = true;
    notifyListeners();

    try {
      final entities = await userTypeRepository.getAll();
      userTypes = entities.map((userType) {
        return UserTypeModel(
          type: userType.name,
          description: userType.description,
          imageUrl: userType.imageUrl,
          value: UserTypeEnum.fromValue(userType.userTypeId ?? 1),
        );
      }).toList();
    } catch (e) {
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
