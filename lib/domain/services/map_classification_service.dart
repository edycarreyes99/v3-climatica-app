import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/repositories/map_classification_repository.dart';
import 'package:v3_climatica_app/domain/models/map_classification_model.dart';

class MapClassificationService extends ChangeNotifier {
  final MapClassificationRepository _repository;

  MapClassificationService(this._repository);

  Future<List<MapClassificationModel>> getAll() async {
    final entities = await _repository.getAll();
    return entities
        .map(
          (e) => MapClassificationModel(
            mapClassificationId: e.mapClassificationId,
            mapTypeId: e.mapTypeId,
            name: e.name,
            description: e.description,
            homologation: e.homologation,
            status: e.status,
          ),
      )
        .toList();
  }
}
