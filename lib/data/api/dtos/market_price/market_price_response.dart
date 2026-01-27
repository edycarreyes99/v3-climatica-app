class MarketPriceResponse {
  final bool success;
  final List<MarketPriceDataResponse>? data;
  final int? errorCode;

  MarketPriceResponse({
    required this.success,
    required this.data,
    this.errorCode,
  });

  factory MarketPriceResponse.fromJson(Map<String, dynamic> json) =>
      MarketPriceResponse(
        success: json['success'],
        data: json['data'] != null
            ? (json['data'] as List)
                  .map((e) => MarketPriceDataResponse.fromJson(e))
                  .toList()
            : <MarketPriceDataResponse>[],
        errorCode: json['errorCode'],
      );

}

class MarketPriceDataResponse {
  final String name;
  final String code;
  final String presentation;
  final String measure;
  final List<MarketPriceDateDataResponse> marketDate;

  MarketPriceDataResponse({
    required this.name,
    required this.code,
    required this.presentation,
    required this.measure,
    required this.marketDate,
  });

  factory MarketPriceDataResponse.fromJson(Map<String, dynamic> json) =>
      MarketPriceDataResponse(
        name: json['name'],
        code: json['code'],
        presentation: json['presentation'],
        measure: json['measure'],
        marketDate: (json['marketDate'] as List)
            .map((e) => MarketPriceDateDataResponse.fromJson(e))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
    'name': name,
    'code': code,
    'presentation': presentation,
    'measure': measure,
    'marketDate': marketDate.map((e) => e.toJson()).toList(),
  };
}

class MarketPriceDateDataResponse {
  final String createdAt; // YYYY-MM-DD
  final List<MarketPriceValueDataResponse> variantData;

  MarketPriceDateDataResponse({
    required this.createdAt,
    required this.variantData,
  });

  factory MarketPriceDateDataResponse.fromJson(Map<String, dynamic> json) =>
      MarketPriceDateDataResponse(
        createdAt: json['createdAt'],
        variantData: (json['variantData'] as List)
            .map((e) => MarketPriceValueDataResponse.fromJson(e))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
    'createdAt': createdAt,
    'variantData': variantData.map((e) => e.toJson()).toList(),
  };
}

class MarketPriceValueDataResponse {
  final String market;
  final num price;

  MarketPriceValueDataResponse({required this.market, required this.price});

  factory MarketPriceValueDataResponse.fromJson(Map<String, dynamic> json) =>
      MarketPriceValueDataResponse(
        market: json['market'],
        price: json['price'],
      );

  Map<String, dynamic> toJson() => {'market': market, 'price': price};
}
