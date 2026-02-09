import 'package:v3_climatica_app/domain/models/pasture_classification_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_cycle_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_file_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_manage_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_nutrition_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_use_model.dart';

class LibraryPastureModel {
  final PastureModel pasture;
  final List<PastureFileModel> pastureFiles;
  final List<PastureManageModel> pastureManages;
  final List<PastureNutritionModel> pastureNutrition;
  final PastureCycleModel pastureCycle;
  final PastureClassificationModel pastureClassification;
  final List<PastureUseModel> pastureUses;

  LibraryPastureModel({
    required this.pasture,
    required this.pastureFiles,
    required this.pastureManages,
    required this.pastureNutrition,
    required this.pastureCycle,
    required this.pastureClassification,
    required this.pastureUses
  });
}
