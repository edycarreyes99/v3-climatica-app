class MarketPriceDailyPriceModel {
  final String code;
  final String name;
  final List<MarketPriceDailyPriceVariantModel> variants;

  MarketPriceDailyPriceModel({
    required this.code,
    required this.name,
    required this.variants,
  });
}

class MarketPriceDailyPriceVariantModel {
  final String presentation;
  final String measure;
  final List<MarketPriceDailyPriceItemModel> variantData;

  MarketPriceDailyPriceVariantModel({
    required this.presentation,
    required this.measure,
    required this.variantData,
  });
}

class MarketPriceDailyPriceItemModel {
  final String market;
  final num price;

  MarketPriceDailyPriceItemModel({
    required this.market,
    required this.price,
  });
}
