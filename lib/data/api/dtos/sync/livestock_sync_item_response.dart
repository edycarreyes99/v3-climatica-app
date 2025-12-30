class LivestockSyncItemResponse {
  final int livestockId;
  final String name;
  final String iconUrl;
  final bool status;
  final String climateDescription;
  final String code;
  final int purposeId;

  LivestockSyncItemResponse({
    required this.livestockId,
    required this.name,
    required this.iconUrl,
    required this.status,
    required this.climateDescription,
    required this.code,
    required this.purposeId,
  });

  factory LivestockSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      LivestockSyncItemResponse(
        livestockId: json['livestockId'] ?? 0,
        name: json['name'] ?? '',
        iconUrl: json['iconUrl'] ?? '',
        status: json['status'] ?? false,
        climateDescription: json['climateDescription'] ?? '',
        code: json['code'] ?? '',
        purposeId: json['purposeId'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
    'livestockId': livestockId,
    'name': name,
    'iconUrl': iconUrl,
    'status': status,
    'climateDescription': climateDescription,
    'code': code,
    'purposeId': purposeId,
  };
}
