class PasturePastureUseModel {
  final int pastureId;
  final int pastureUseId;

  PasturePastureUseModel({
    required this.pastureId,
    required this.pastureUseId,
  });

  factory PasturePastureUseModel.fromJson(Map<String, dynamic> json) {
    return PasturePastureUseModel(
      pastureId: json["pastureId"] ?? 0,
      pastureUseId: json["pastureUseId"] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "pastureId": pastureId,
      "pastureUseId": pastureUseId,
    };
  }
}
