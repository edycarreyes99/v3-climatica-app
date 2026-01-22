import 'package:v3_climatica_app/domain/models/livestock_birth_weight_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_characteristic_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_characteristic_type_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_file_model.dart';

import 'livestock_management_model.dart';
import 'livestock_model.dart';
import 'livestock_productivity_model.dart';

class LibraryLivestockModel {
  final LivestockModel livestockModel;
  final List<LivestockBirthWeightModel> birthWeights;
  final List<LivestockCharacteristicModel> livestockCharacteristics;
  final List<LivestockFileModel> livestockFiles;
  final List<LivestockManagementModel> livestockManagements;
  final List<LivestockProductivityModel> livestockProductivity;

  LibraryLivestockModel({
    required this.livestockModel,
    required this.birthWeights,
    required this.livestockCharacteristics,
    required this.livestockFiles,
    required this.livestockManagements,
    required this.livestockProductivity,
  });
}
