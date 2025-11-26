import 'package:v3_climatica_app/core/enums/table_info_enum.dart';
import 'package:v3_climatica_app/data/api/controllers/onboarding_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/onboarding/onboarding_response.dart';
import 'package:v3_climatica_app/data/db/dao/onboarding_dao.dart';
import 'package:v3_climatica_app/data/db/entities/onboarding_entity.dart';
import 'package:v3_climatica_app/domain/helpers/translation_helper.dart';

class OnboardingRepository {
  final OnboardingDao _dao;
  final OnboardingController _controller;

  OnboardingRepository(this._dao, this._controller);

  Future<List<OnboardingEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncOnboarding() async {
    final OnboardingResponse response = await _controller.syncOnboarding();

    if (response.data == null) {
      return;
    }

    final onboardingItems = response.data!.onboardingList;
    final translations = response.data!.translationList;

    final onboardingItemsJson = onboardingItems
        .map((e) => e.toJson())
        .toList();

    final translationList = applyTranslationToData(
      tableId: TableInfoEnum.onboarding.value,
      primaryKey: 'onboardingId',
      data: onboardingItemsJson,
      translations: translations,
    );

    final translatedItems = translationList
        .map((e) => OnboardingItemResponse.fromJson(e))
        .toList();

    final entities = translatedItems.map((dto) {
      return OnboardingEntity(
        onboardingId: dto.onboardingId,
        title: dto.title,
        description: dto.description,
        image: dto.image,
      );
    }).toList();

    return _dao.syncOnboarding(entities);
  }
}
