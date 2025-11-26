import 'package:v3_climatica_app/core/enums/table_info_enum.dart';
import 'package:v3_climatica_app/data/api/controllers/user_type_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user_type/user_types_response.dart';
import 'package:v3_climatica_app/data/db/dao/user_type_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_type_entity.dart';
import 'package:v3_climatica_app/domain/helpers/translation_helper.dart';

class UserTypeRepository {
  final UserTypeDao _dao;
  final UserTypeController _controller;

  UserTypeRepository(this._dao, this._controller);

  Future<List<UserTypeEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncUserTypes() async {
    final response = await _controller.syncUserType();

    if (response.data == null) {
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

    return _dao.syncUserType(entities);
  }
}
