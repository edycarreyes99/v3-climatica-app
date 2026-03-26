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
  final int riskAnalysisId;
  final double riskScore;
  final String riskClassificationName;
  final String riskClassificationColor;
  final String creditPolicy;
  final List<RiskAnalysisMessage> riskAnalysisListMessages;
  final List<RiskAnalysisWarningMessage> riskAnalysisListWarningMessages;
  final List<RiskAnalysisSmartCropAlternative> riskAnalysisSmartCropAlternatives;
  final RiskAnalysisH2O riskAnalysisH2O;
  final List<dynamic> riskAnalysisManagement;
  final dynamic riskAnalysisDeforestationRate;
  final List<dynamic> riskAnalysisVarietyCropCompatibility;
  final List<RiskAnalysisHarvestProjectionMessage> riskAnalysisHarvestProjectionMessages;
  final CropsDetails cropsDetails;
  final LivestockDetails livestockDetails;
  final QueryInformation queryInformation;
  final DataGraph dataGraph;
  final DataCO2 dataCO2;

  RiskScoreData({
    required this.riskAnalysisId,
    required this.riskScore,
    required this.riskClassificationName,
    required this.riskClassificationColor,
    required this.creditPolicy,
    required this.riskAnalysisListMessages,
    required this.riskAnalysisListWarningMessages,
    required this.riskAnalysisSmartCropAlternatives,
    required this.riskAnalysisH2O,
    required this.riskAnalysisManagement,
    required this.riskAnalysisDeforestationRate,
    required this.riskAnalysisVarietyCropCompatibility,
    required this.riskAnalysisHarvestProjectionMessages,
    required this.cropsDetails,
    required this.livestockDetails,
    required this.queryInformation,
    required this.dataGraph,
    required this.dataCO2,
  });

  factory RiskScoreData.fromJson(Map<String, dynamic> json) => RiskScoreData(
        riskAnalysisId: json["riskAnalysisId"] ?? 0,
        riskScore: (json["riskScore"] ?? 0.0).toDouble(),
        riskClassificationName: json["riskClassificationName"] ?? '',
        riskClassificationColor: json["riskClassificationColor"] ?? '',
        creditPolicy: json["creditPolicy"] ?? '',
        riskAnalysisListMessages: (json["riskAnalysisListMessages"] as List?)
                ?.map((x) => RiskAnalysisMessage.fromJson(x))
                .toList() ??
            [],
        riskAnalysisListWarningMessages:
            (json["riskAnalysisListWarningMessages"] as List?)
                    ?.map((x) => RiskAnalysisWarningMessage.fromJson(x))
                    .toList() ??
                [],
        riskAnalysisSmartCropAlternatives:
            (json["riskAnalysisSmartCropAlternatives"] as List?)
                    ?.map((x) => RiskAnalysisSmartCropAlternative.fromJson(x))
                    .toList() ??
                [],
        riskAnalysisH2O: RiskAnalysisH2O.fromJson(json["riskAnalysisH2O"] ?? {}),
        riskAnalysisManagement: json["riskAnalysisManagement"] ?? [],
        riskAnalysisDeforestationRate: json["riskAnalysisDeforestationRate"],
        riskAnalysisVarietyCropCompatibility:
            json["riskAnalysisVarietyCropCompatibility"] ?? [],
        riskAnalysisHarvestProjectionMessages:
            (json["riskAnalysisHarvestProjectionMessages"] as List?)
                    ?.map((x) => RiskAnalysisHarvestProjectionMessage.fromJson(x))
                    .toList() ??
                [],
        cropsDetails: CropsDetails.fromJson(json["cropsDetails"] ?? {}),
        livestockDetails: LivestockDetails.fromJson(json["livestockDetails"] ?? {}),
        queryInformation: QueryInformation.fromJson(json["queryInformation"] ?? {}),
        dataGraph: DataGraph.fromJson(json["dataGraph"] ?? {}),
        dataCO2: DataCO2.fromJson(json["dataCO2"] ?? {}),
      );
}

class RiskAnalysisMessage {
  final String messageTitle;
  final String classificationRiskName;
  final String message;

  RiskAnalysisMessage({
    required this.messageTitle,
    required this.classificationRiskName,
    required this.message,
  });

  factory RiskAnalysisMessage.fromJson(Map<String, dynamic> json) =>
      RiskAnalysisMessage(
        messageTitle: json["messageTitle"] ?? '',
        classificationRiskName: json["classificationRiskName"] ?? '',
        message: json["message"] ?? '',
      );
}

class RiskAnalysisWarningMessage {
  final String message;
  final String color;

  RiskAnalysisWarningMessage({
    required this.message,
    required this.color,
  });

  factory RiskAnalysisWarningMessage.fromJson(Map<String, dynamic> json) =>
      RiskAnalysisWarningMessage(
        message: json["message"] ?? '',
        color: json["color"] ?? '',
      );
}

class RiskAnalysisSmartCropAlternative {
  final String cropName;
  final String cropVarietyName;
  final String geneticMaterial;
  final String cycleDuration;
  final String? lifeSpanInYears;
  final double riskScore;
  final String riskClassification;

  RiskAnalysisSmartCropAlternative({
    required this.cropName,
    required this.cropVarietyName,
    required this.geneticMaterial,
    required this.cycleDuration,
    this.lifeSpanInYears,
    required this.riskScore,
    required this.riskClassification,
  });

  factory RiskAnalysisSmartCropAlternative.fromJson(Map<String, dynamic> json) =>
      RiskAnalysisSmartCropAlternative(
        cropName: json["cropName"] ?? '',
        cropVarietyName: json["cropVarietyName"] ?? '',
        geneticMaterial: json["geneticMaterial"] ?? '',
        cycleDuration: (json["cycleDuration"] ?? '').toString(),
        lifeSpanInYears: json["lifeSpanInYears"]?.toString(),
        riskScore: (json["riskScore"] ?? 0.0).toDouble(),
        riskClassification: json["riskClassification"] ?? '',
      );
}

class RiskAnalysisH2O {
  final String? cultivo;
  final String? variedad;
  final String? fechaSiembra;
  final int? totaldias;
  final List<H2OMessage> mensajes;

  RiskAnalysisH2O({
    this.cultivo,
    this.variedad,
    this.fechaSiembra,
    this.totaldias,
    required this.mensajes,
  });

  factory RiskAnalysisH2O.fromJson(Map<String, dynamic> json) => RiskAnalysisH2O(
        cultivo: json["cultivo"],
        variedad: json["variedad"],
        fechaSiembra: json["fechaSiembra"],
        totaldias: json["totaldias"],
        mensajes: (json["mensajes"] as List?)
                ?.map((x) => H2OMessage.fromJson(x))
                .toList() ??
            [],
      );
}

class H2OMessage {
  final int etapa;
  final String etapaNombre;
  final int diasEtapas;
  final double peDecenalm3;
  final double vAcRiego;
  final double aporteLluvia;

  H2OMessage({
    required this.etapa,
    required this.etapaNombre,
    required this.diasEtapas,
    required this.peDecenalm3,
    required this.vAcRiego,
    required this.aporteLluvia,
  });

  factory H2OMessage.fromJson(Map<String, dynamic> json) => H2OMessage(
        etapa: json["etapa"] ?? 0,
        etapaNombre: json["etapaNombre"] ?? '',
        diasEtapas: json["diasEtapas"] ?? 0,
        peDecenalm3: (json["peDecenalm3"] ?? 0.0).toDouble(),
        vAcRiego: (json["vAcRiego"] ?? 0.0).toDouble(),
        aporteLluvia: (json["aporteLluvia"] ?? 0.0).toDouble(),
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

class CropsDetails {
  final String? cropName;
  final String? cropVarietyName;
  final String? farmName;

  CropsDetails({this.cropName, this.cropVarietyName, this.farmName});

  factory CropsDetails.fromJson(Map<String, dynamic> json) => CropsDetails(
        cropName: json["cropName"],
        cropVarietyName: json["cropVarietyName"],
        farmName: json["farmName"],
      );
}

class LivestockDetails {
  final String? cattleBreedName;
  final String? purpose;

  LivestockDetails({this.cattleBreedName, this.purpose});

  factory LivestockDetails.fromJson(Map<String, dynamic> json) =>
      LivestockDetails(
        cattleBreedName: json["cattleBreedName"],
        purpose: json["purpose"],
      );
}

class QueryInformation {
  final dynamic smartCropInformation;

  QueryInformation({this.smartCropInformation});

  factory QueryInformation.fromJson(Map<String, dynamic> json) =>
      QueryInformation(
        smartCropInformation: json["smartCropInformation"],
      );
}

class DataGraph {
  final List<DecennialClimaticData> decennialClimaticData;
  final List<ClimaticVariableCropVariety> climaticVariableCropVariety;
  final List<dynamic> thresholdDataPasturesAndCattle;

  DataGraph({
    required this.decennialClimaticData,
    required this.climaticVariableCropVariety,
    required this.thresholdDataPasturesAndCattle,
  });

  factory DataGraph.fromJson(Map<String, dynamic> json) => DataGraph(
        decennialClimaticData: (json["decennialClimaticData"] as List?)
                ?.map((x) => DecennialClimaticData.fromJson(x))
                .toList() ??
            [],
        climaticVariableCropVariety: (json["climaticVariableCropVariety"] as List?)
                ?.map((x) => ClimaticVariableCropVariety.fromJson(x))
                .toList() ??
            [],
        thresholdDataPasturesAndCattle:
            json["thresholdDataPasturesAndCattle"] ?? [],
      );
}

class DecennialClimaticData {
  final String date;
  final double precipitation;
  final double humidityRelative;
  final double tempMean;
  final double tempMax;
  final double tempMin;

  DecennialClimaticData({
    required this.date,
    required this.precipitation,
    required this.humidityRelative,
    required this.tempMean,
    required this.tempMax,
    required this.tempMin,
  });

  factory DecennialClimaticData.fromJson(Map<String, dynamic> json) =>
      DecennialClimaticData(
        date: json["date"] ?? '',
        precipitation: (json["precipitation"] ?? 0.0).toDouble(),
        humidityRelative: (json["humidityRelative"] ?? 0.0).toDouble(),
        tempMean: (json["tempMean"] ?? 0.0).toDouble(),
        tempMax: (json["tempMax"] ?? 0.0).toDouble(),
        tempMin: (json["tempMin"] ?? 0.0).toDouble(),
      );
}

class ClimaticVariableCropVariety {
  final int idVariableClimatic;
  final String abreviation;
  final double max;
  final double min;

  ClimaticVariableCropVariety({
    required this.idVariableClimatic,
    required this.abreviation,
    required this.max,
    required this.min,
  });

  factory ClimaticVariableCropVariety.fromJson(Map<String, dynamic> json) =>
      ClimaticVariableCropVariety(
        idVariableClimatic: json["idVariableClimatic"] ?? 0,
        abreviation: json["abreviation"] ?? '',
        max: (json["max"] ?? 0.0).toDouble(),
        min: (json["min"] ?? 0.0).toDouble(),
      );
}

class DataCO2 {
  final String message;
  final int classificationCO2;
  final int levelCO2;
  final String classificationLevelCO2;
  final String cosRangeValueText;
  final String cO2RangeValueText;

  DataCO2({
    required this.message,
    required this.classificationCO2,
    required this.levelCO2,
    required this.classificationLevelCO2,
    required this.cosRangeValueText,
    required this.cO2RangeValueText,
  });

  factory DataCO2.fromJson(Map<String, dynamic> json) => DataCO2(
        message: json["message"] ?? '',
        classificationCO2: json["classificationCO2"] ?? 0,
        levelCO2: json["levelCO2"] ?? 0,
        classificationLevelCO2: json["classificationLevelCO2"] ?? '',
        cosRangeValueText: json["cosRangeValueText"] ?? '',
        cO2RangeValueText: json["cO2RangeValueText"] ?? '',
      );
}
