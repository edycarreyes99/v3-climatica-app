class CultivationFrequencyModel {
  final int cultivationFrequencyId;
  final String name;
  final String? description;
  final bool status;

  CultivationFrequencyModel({
    required this.cultivationFrequencyId,
    required this.name,
    this.description,
    required this.status,
  });

  factory CultivationFrequencyModel.fromJson(Map<String, dynamic> json) {
    return CultivationFrequencyModel(
      cultivationFrequencyId: json['cultivationFrequencyId'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
      status: json['status'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cultivationFrequencyId': cultivationFrequencyId,
      'name': name,
      'description': description,
      'status': status,
    };
  }
}
