class MarketPriceModel {
  final String name;
  final String code;
  final String presentation;
  final String measure;
  final List<MarketPriceDateModel> marketDate;

  MarketPriceModel({
    required this.name,
    required this.code,
    required this.presentation,
    required this.measure,
    required this.marketDate,
  });
}

class MarketPriceDateModel {
  /// YYYY-MM-DD
  final String createdAt;
  final List<MarketPriceItemModel> variantData;

  MarketPriceDateModel({
    required this.createdAt,
    required this.variantData,
  });
}

class MarketPriceItemModel {
  final String market;
  final num price;

  MarketPriceItemModel({
    required this.market,
    required this.price,
  });
}
