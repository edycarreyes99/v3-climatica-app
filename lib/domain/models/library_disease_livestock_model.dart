import 'package:v3_climatica_app/domain/models/disease_livestock_classification_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_file_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_prevention_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_symptom_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_transmission_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_treatment_model.dart';

class LibraryDiseaseLivestockModel {
  final DiseaseLivestockModel diseaseLivestockModel;
  final List<DiseaseLivestockClassificationModel> diseaseLivestockClassifications;
  final List<DiseaseLivestockFileModel> diseaseLivestockFiles;
  final List<DiseaseLivestockPreventionModel> diseaseLivestockPreventions;
  final List<DiseaseLivestockSymptomModel> diseaseLivestockSymptoms;
  final List<DiseaseLivestockTransmissionModel> diseaseLivestockTransmissions;
  final List<DiseaseLivestockTreatmentModel> diseaseLivestockTreatments;

  LibraryDiseaseLivestockModel({
    required this.diseaseLivestockModel,
    required this.diseaseLivestockClassifications,
    required this.diseaseLivestockFiles,
    required this.diseaseLivestockPreventions,
    required this.diseaseLivestockSymptoms,
    required this.diseaseLivestockTransmissions,
    required this.diseaseLivestockTreatments,
  });
}
