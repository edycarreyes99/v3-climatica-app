import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/data/api/controllers/farm_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_highlight_response.dart';
import 'package:v3_climatica_app/data/db/entities/farm_highlight_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_highlight_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/farm_highlight_model.dart';

class FarmHighlightService extends ChangeNotifier {
  final FarmHighlightRepository farmHighlightRepository;
  final FarmController farmController;
  final AuthPreferences authPreferences;

  FarmHighlightService({
    required this.farmHighlightRepository,
    required this.authPreferences,
    required this.farmController,
  });

  Future<bool> syncFarmHighlight() async {
    try {
      final FarmHighlightResponse response = await farmController
          .highlightFarm();

      // ---------------- highlightFarm ----------------
      final highlightFarmEntities = response.data.map((dto) {
        return FarmHighlightEntity(
          imageUrl: dto.imageUrl,
          name: dto.name,
          description: dto.description,
          type: dto.type,
          id: dto.id,
        );
      }).toList();

      await farmHighlightRepository.syncFarmHighlight(highlightFarmEntities);

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<FarmHighlightModel>> loadFarmHighlight() async {
    final entities = await farmHighlightRepository.getAll();

    return entities.map((e) {
      return FarmHighlightModel(
        imageUrl: e.imageUrl,
        name: e.name,
        description: e.description,
        type: e.type,
        id: e.id,
      );
    }).toList();
  }
}
