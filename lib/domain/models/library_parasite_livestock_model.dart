import 'package:v3_climatica_app/domain/models/parasite_file_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_control_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_damage_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_model.dart';

class LibraryParasiteLivestockModel {
  final ParasiteLivestockModel? parasiteLivestock;
  final List<ParasiteFileModel> parasiteFiles;
  final List<ParasiteLivestockControlModel> parasiteLivestockControls;
  final List<ParasiteLivestockDamageModel> parasiteLivestockDamages;

  LibraryParasiteLivestockModel({
    this.parasiteLivestock,
    required this.parasiteFiles,
    required this.parasiteLivestockControls,
    required this.parasiteLivestockDamages,
  });
}
