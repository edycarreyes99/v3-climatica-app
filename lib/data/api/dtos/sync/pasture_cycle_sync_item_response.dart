class PastureCycleSyncItemResponse {
  final int pastureCycleId;
  final String name;
  final bool status;

  PastureCycleSyncItemResponse({
    required this.pastureCycleId,
    required this.name,
    required this.status,
  });

  factory PastureCycleSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      PastureCycleSyncItemResponse(
        pastureCycleId: json['pastureCycleId'] ?? 0,
        name: json['name'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'pastureCycleId': pastureCycleId,
    'name': name,
    'status': status,
  };
}
