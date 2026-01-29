import 'package:v3_climatica_app/domain/models/crop_disease_crop_model.dart';
import 'package:v3_climatica_app/domain/models/disease_crop_file_model.dart';
import 'package:v3_climatica_app/domain/models/disease_crop_model.dart';

class LibraryDiseaseCropModel {
  final DiseaseCropModel diseaseCropModel;
  final List<DiseaseCropFileModel> diseaseCropFiles;
  final List<CropDiseaseCropModel> cropDiseaseCrops;

  LibraryDiseaseCropModel({
    required this.diseaseCropModel,
    required this.diseaseCropFiles,
    required this.cropDiseaseCrops,
  });
}
