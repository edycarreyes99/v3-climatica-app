class CategorySyncResponse {
  final bool success;
  final List<CategorySyncDataResponse> data;

  CategorySyncResponse({required this.success, required this.data});

  factory CategorySyncResponse.fromJson(Map<String, dynamic> json) =>
      CategorySyncResponse(
        success: json['success'],
        data: (json['data'] as List)
            .map((e) => CategorySyncDataResponse.fromJson(e))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data.map((e) => e.toJson()).toList(),
  };
}

class CategorySyncDataResponse {
  final int categoryId;
  final String name;
  final bool disabled;

  CategorySyncDataResponse({
    required this.categoryId,
    required this.name,
    required this.disabled,
  });

  factory CategorySyncDataResponse.fromJson(Map<String, dynamic> json) =>
      CategorySyncDataResponse(
        categoryId: json['categoryId'],
        name: json['name'],
        disabled: json['disabled'],
      );

  Map<String, dynamic> toJson() => {
    'categoryId': categoryId,
    'name': name,
    'disabled': disabled,
  };
}
