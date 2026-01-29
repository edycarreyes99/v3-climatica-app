import 'package:v3_climatica_app/domain/models/pest_crop_model.dart';
import 'package:v3_climatica_app/domain/models/pest_file_model.dart';
import 'package:v3_climatica_app/domain/models/pest_model.dart';

class LibraryPestModel {
  final PestModel pestModel;
  final List<PestFileModel> pestFiles;
  final List<PestCropModel> pestCrops;

  LibraryPestModel({required this.pestModel, required this.pestFiles, required this.pestCrops});
}
