class GenderSyncItemResponse {
  final int genderId;
  final String name;
  final bool status;

  GenderSyncItemResponse({required this.genderId, required this.name, required this.status});

  factory GenderSyncItemResponse.fromJson(Map<String, dynamic> json) => GenderSyncItemResponse(
    genderId: json['genderId'] ?? 0,
    name: json['name'] ?? '',
    status: json['status'] ?? false,
  );

  Map<String, dynamic> toJson() => {'genderId': genderId, 'name': name, 'status': status};
}
