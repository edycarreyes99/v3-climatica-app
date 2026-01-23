import 'package:v3_climatica_app/domain/models/crop_file_model.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/crop_practice_model.dart';
import 'package:v3_climatica_app/domain/models/crop_variety_model.dart';

class LibraryCropModel {
  final CropModel crop;
  final List<CropFileModel> cropFiles;
  final List<CropPracticeModel> cropPractices;
  final List<CropVarietyModel> cropVarieties;

  LibraryCropModel({
    required this.crop,
    required this.cropFiles,
    required this.cropPractices,
    required this.cropVarieties,
  });
}
