class FarmHighlightResponse {
  final bool success;
  final List<FarmHighlightDataResponse> data;
  final int? errorCode;

  FarmHighlightResponse({required this.success, required this.data, this.errorCode});

  factory FarmHighlightResponse.fromJson(Map<String, dynamic> json) =>
      FarmHighlightResponse(
        success: json['success'],
        data: (json['data'] as List)
            .map((e) => FarmHighlightDataResponse.fromJson(e))
            .toList(),
        errorCode: json['errorCode']
      );

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data.map((e) => e.toJson()).toList(),
    'errorCode': errorCode
  };
}

class FarmHighlightDataResponse {
  final String imageUrl;
  final String name;
  final String description;
  final int type;
  final int id;

  FarmHighlightDataResponse({
    required this.imageUrl,
    required this.name,
    required this.description,
    required this.type,
    required this.id,
  });

  factory FarmHighlightDataResponse.fromJson(Map<String, dynamic> json) =>
      FarmHighlightDataResponse(
        imageUrl: json['imageUrl'],
        name: json['name'],
        description: json['description'],
        type: json['type'],
        id: json['id'],
      );

  Map<String, dynamic> toJson() => {
    'imageUrl': imageUrl,
    'name': name,
    'description': description,
    'type': type,
    'id': id,
  };
}
