class ProducerExperienceSyncItemResponse {
  final int producerExperienceId;
  final String name;
  final String description;
  final bool status;
  final int sortOrder;

  ProducerExperienceSyncItemResponse({
    required this.producerExperienceId,
    required this.name,
    required this.description,
    required this.status,
    required this.sortOrder,
  });

  factory ProducerExperienceSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      ProducerExperienceSyncItemResponse(
        producerExperienceId: json['producerExperienceId'] ?? 0,
        name: json['name'] ?? '',
        description: json['description'] ?? '',
        status: json['status'] ?? false,
        sortOrder: json['sortOrder'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
    'producerExperienceId': producerExperienceId,
    'name': name,
    'description': description,
    'status': status,
    'sortOrder': sortOrder,
  };
}
