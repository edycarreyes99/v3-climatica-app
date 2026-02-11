import 'package:floor/floor.dart';

@Entity(tableName: 'FarmLivestockHealthDiseaseQuery')
class FarmLivestockHealthDiseaseQuery {
  @PrimaryKey()
  int diseaseLivestockId;

  String diseaseLivestockName;

  String diseaseLivestockSymptomDescription;

  String thumbnail;

  FarmLivestockHealthDiseaseQuery({
    required this.diseaseLivestockId,
    required this.diseaseLivestockName,
    required this.diseaseLivestockSymptomDescription,
    required this.thumbnail,
  });
}
