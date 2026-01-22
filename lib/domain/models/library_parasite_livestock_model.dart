import 'package:v3_climatica_app/domain/models/parasite_file_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_classification_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_control_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_control_type_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_damage_model.dart';

class LibraryParasiteLivestockModel {
  final List<ParasiteFileModel> parasiteFiles;
  final List<ParasiteLivestockClassificationModel> parasiteLivestockClassifications;
  final List<ParasiteLivestockControlModel> parasiteLivestockControls;
  final List<ParasiteLivestockControlTypeModel> parasiteLivestockControlTypes;
  final List<ParasiteLivestockDamageModel> parasiteLivestockDamages;

  LibraryParasiteLivestockModel({
    required this.parasiteFiles,
    required this.parasiteLivestockClassifications,
    required this.parasiteLivestockControls,
    required this.parasiteLivestockControlTypes,
    required this.parasiteLivestockDamages,
  });
}
