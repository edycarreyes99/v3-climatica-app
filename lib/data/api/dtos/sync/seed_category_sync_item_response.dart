class SeedCategorySyncItemResponse {
  final int seedCategoryId;
  final String name;
  final String description;
  final bool status;
  final int sortOrder;

  SeedCategorySyncItemResponse({
    required this.seedCategoryId,
    required this.name,
    required this.description,
    required this.status,
    required this.sortOrder,
  });

  factory SeedCategorySyncItemResponse.fromJson(Map<String, dynamic> json) =>
      SeedCategorySyncItemResponse(
        seedCategoryId: json['seedCategoryId'] ?? 0,
        name: json['name'] ?? '',
        description: json['description'] ?? '',
        status: json['status'] ?? false,
        sortOrder: json['sortOrder'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
    'seedCategoryId': seedCategoryId,
    'name': name,
    'description': description,
    'status': status,
    'sortOrder': sortOrder,
  };
}
