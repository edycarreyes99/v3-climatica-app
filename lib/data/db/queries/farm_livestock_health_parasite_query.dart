import 'package:floor/floor.dart';

@Entity(tableName: 'FarmLivestockHealthParasiteQuery')
class FarmLivestockHealthParasiteQuery {
  @PrimaryKey()
  int parasiteLivestockId;

  String parasiteLivestockName;

  String parasiteLivestockDamageDescription;

  String thumbnail;

  FarmLivestockHealthParasiteQuery({
    required this.parasiteLivestockId,
    required this.parasiteLivestockName,
    required this.parasiteLivestockDamageDescription,
    required this.thumbnail,
  });
}
