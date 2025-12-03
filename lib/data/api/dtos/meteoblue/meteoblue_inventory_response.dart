class MeteoblueInventoryResponse {
  final Map<String, dynamic> data;

  MeteoblueInventoryResponse({required this.data});

  factory MeteoblueInventoryResponse.fromJson(Map<String, dynamic> json) {
    return MeteoblueInventoryResponse(data: json);
  }

  Map<String, dynamic> toJson() => data;
}