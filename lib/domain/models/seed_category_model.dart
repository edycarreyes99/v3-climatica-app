class SeedCategoryModel {
  final int seedCategoryId;
  final String name;
  final String description;
  final bool status;
  final int sortOrder;

  SeedCategoryModel({
    required this.seedCategoryId,
    required this.name,
    required this.description,
    required this.status,
    required this.sortOrder,
  });
}
