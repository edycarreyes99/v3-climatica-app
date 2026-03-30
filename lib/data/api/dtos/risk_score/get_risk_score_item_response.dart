class GetRiskScoreItemResponse {
  final bool success;
  final RiskScoreData? data;
  final String? message;
  final int? messageCode;

  GetRiskScoreItemResponse({
    required this.success,
    this.data,
    this.message,
    this.messageCode,
  });

  factory GetRiskScoreItemResponse.fromJson(Map<String, dynamic> json) =>
      GetRiskScoreItemResponse(
        success: json["success"] ?? false,
        data: json["data"] != null ? RiskScoreData.fromJson(json["data"]) : null,
        message: json["message"],
        messageCode: json["messageCode"],
      );
}

class RiskScoreData {
  final double riskScore;
  final List<RiskAnalysisSmartCropAlternative> riskAnalysisSmartCropAlternatives;
  final List<RiskAnalysisHarvestProjectionMessage> riskAnalysisHarvestProjectionMessages;
  final DataCO2 dataCO2;

  RiskScoreData({
    required this.riskScore,
    required this.riskAnalysisSmartCropAlternatives,
    required this.riskAnalysisHarvestProjectionMessages,
    required this.dataCO2,
  });

  factory RiskScoreData.fromJson(Map<String, dynamic> json) => RiskScoreData(
        riskScore: (json["riskScore"] ?? 0.0).toDouble(),
        riskAnalysisSmartCropAlternatives:
            (json["riskAnalysisSmartCropAlternatives"] as List?)
                    ?.map((x) => RiskAnalysisSmartCropAlternative.fromJson(x))
                    .toList() ??
                [],
        riskAnalysisHarvestProjectionMessages:
            (json["riskAnalysisHarvestProjectionMessages"] as List?)
                    ?.map((x) => RiskAnalysisHarvestProjectionMessage.fromJson(x))
                    .toList() ??
                [],
        dataCO2: DataCO2.fromJson(json["dataCO2"] ?? {}),
      );
}

class RiskAnalysisSmartCropAlternative {
  final String cropName;
  final String cropVarietyName;

  RiskAnalysisSmartCropAlternative({
    required this.cropName,
    required this.cropVarietyName,
  });

  factory RiskAnalysisSmartCropAlternative.fromJson(Map<String, dynamic> json) =>
      RiskAnalysisSmartCropAlternative(
        cropName: json["cropName"] ?? '',
        cropVarietyName: json["cropVarietyName"] ?? '',
      );
}

class RiskAnalysisHarvestProjectionMessage {
  final String message;

  RiskAnalysisHarvestProjectionMessage({required this.message});

  factory RiskAnalysisHarvestProjectionMessage.fromJson(Map<String, dynamic> json) =>
      RiskAnalysisHarvestProjectionMessage(
        message: json["message"] ?? '',
      );
}

class DataCO2 {
  final int classificationCO2;
  final String cosRangeValueText;
  final String cO2RangeValueText;

  DataCO2({
    required this.classificationCO2,
    required this.cosRangeValueText,
    required this.cO2RangeValueText,
  });

  factory DataCO2.fromJson(Map<String, dynamic> json) => DataCO2(
        classificationCO2: json["classificationCO2"] ?? 0,
        cosRangeValueText: json["cosRangeValueText"] ?? '',
        cO2RangeValueText: json["cO2RangeValueText"] ?? '',
      );
}
