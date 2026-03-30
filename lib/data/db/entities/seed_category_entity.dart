import 'package:floor/floor.dart';

@Entity(tableName: 'SeedCategory')
class SeedCategoryEntity {
  @PrimaryKey()
  final int seedCategoryId;
  final String name;
  final String description;
  final bool status;
  final int sortOrder;

  SeedCategoryEntity({
    required this.seedCategoryId,
    required this.name,
    required this.description,
    required this.status,
    required this.sortOrder,
  });
}
