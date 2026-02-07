import 'package:v3_climatica_app/core/enums/library_item_type_enum.dart';
import 'package:v3_climatica_app/core/enums/library_search_category_enum.dart';
import 'package:v3_climatica_app/domain/models/library_search_models.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_service.dart';
import 'package:v3_climatica_app/domain/services/pest_service.dart';
import 'package:v3_climatica_app/domain/services/disease_crop_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/disease_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_service.dart';

// models
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/pest_model.dart';
import 'package:v3_climatica_app/domain/models/disease_crop_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';

class LibrarySearchService {
  final CropService cropService;
  final PestService pestService;
  final DiseaseCropService diseaseCropService;

  final LivestockService livestockService;
  final ParasiteLivestockService parasiteLivestockService;
  final DiseaseLivestockService diseaseLivestockService;

  final PastureService pastureService;

  LibrarySearchService({
    required this.cropService,
    required this.pestService,
    required this.diseaseCropService,
    required this.livestockService,
    required this.parasiteLivestockService,
    required this.diseaseLivestockService,
    required this.pastureService,
  });

  Future<List<LibrarySearchItem>> loadAll() async {
    final results = await Future.wait([
      _loadCrops(),
      _loadPests(),
      _loadDiseaseCrops(),
      _loadLivestock(),
      _loadParasites(),
      _loadDiseaseLivestock(),
      _loadPastures(),
    ]);

    return results.expand((e) => e).toList();
  }

  // -------------------------
  // CROPS (Category: crops)
  // -------------------------
  Future<List<LibrarySearchItem>> _loadCrops() async {
    final List<CropModel> crops = await cropService.loadCrop();
    return crops
        .map(
          (c) => LibrarySearchItem(
            id: c.cropId,
            title: c.name,
            subtitle: c.scientificallyName,
            type: LibraryItemTypeEnum.crop,
            category: LibrarySearchCategoryEnum.crops,
          ),
        )
        .toList();
  }

  // -------------------------
  // PEST (Category: crops)
  // -------------------------
  Future<List<LibrarySearchItem>> _loadPests() async {
    final List<PestModel> pests = await pestService.loadPests();
    return pests
        .map(
          (p) => LibrarySearchItem(
            id: p.pestId,
            title: p.name,
            subtitle: p.scientificallyName,
            type: LibraryItemTypeEnum.pest,
            category: LibrarySearchCategoryEnum.crops,
          ),
        )
        .toList();
  }

  // -------------------------
  // DISEASE CROP (Category: crops)
  // -------------------------
  Future<List<LibrarySearchItem>> _loadDiseaseCrops() async {
    final List<DiseaseCropModel> diseases = await diseaseCropService
        .loadDiseaseCrops();
    return diseases
        .map(
          (d) => LibrarySearchItem(
            id: d.diseaseCropId,
            title: d.name,
            subtitle: d.scientificallyName,
            type: LibraryItemTypeEnum.diseaseCrop,
            category: LibrarySearchCategoryEnum.crops,
          ),
        )
        .toList();
  }

  // -------------------------
  // LIVESTOCK (Category: livestock)
  // -------------------------
  Future<List<LibrarySearchItem>> _loadLivestock() async {
    final List<LivestockModel> list = await livestockService.loadLivestock();
    return list
        .map(
          (l) => LibrarySearchItem(
            id: l.livestockId,
            title: l.name,
            subtitle: null,
            type: LibraryItemTypeEnum.livestock,
            category: LibrarySearchCategoryEnum.livestock,
          ),
        )
        .toList();
  }

  // -------------------------
  // PARASITE (Category: livestock)
  // -------------------------
  Future<List<LibrarySearchItem>> _loadParasites() async {
    final List<ParasiteLivestockModel> parasites =
        await parasiteLivestockService.loadParasiteLivestock();

    return parasites
        .map(
          (p) => LibrarySearchItem(
            id: p.parasiteLivestockId,
            title: p.name,
            subtitle: p.scientificallyName,
            type: LibraryItemTypeEnum.parasite,
            category: LibrarySearchCategoryEnum.livestock,
          ),
        )
        .toList();
  }

  // -------------------------
  // DISEASE LIVESTOCK (Category: livestock)
  // -------------------------
  Future<List<LibrarySearchItem>> _loadDiseaseLivestock() async {
    final List<DiseaseLivestockModel> diseases = await diseaseLivestockService
        .loadDiseaseLivestock();

    return diseases
        .map(
          (d) => LibrarySearchItem(
            id: d.diseaseLivestockId,
            title: d.name,
            subtitle: d.causalAgent,
            type: LibraryItemTypeEnum.diseaseLivestock,
            category: LibrarySearchCategoryEnum.livestock,
          ),
        )
        .toList();
  }

  // -------------------------
  // PASTURE (Category: pasture)
  // -------------------------
  Future<List<LibrarySearchItem>> _loadPastures() async {
    final List<PastureModel> pastures = await pastureService.loadPasture();
    return pastures
        .map(
          (p) => LibrarySearchItem(
            id: p.pastureId,
            title: p.name,
            subtitle: null,
            type: LibraryItemTypeEnum.pasture,
            category: LibrarySearchCategoryEnum.pasture,
          ),
        )
        .toList();
  }
}
