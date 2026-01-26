// market_price_daily_price_response.dart

class MarketPriceDailyPriceResponse {
  final bool success;
  final List<String> data;
  final int? errorCode;

  MarketPriceDailyPriceResponse({
    required this.success,
    required this.data,
    this.errorCode,
  });

  factory MarketPriceDailyPriceResponse.fromJson(Map<String, dynamic> json) {
    return MarketPriceDailyPriceResponse(
      success: (json['success'] ?? false) as bool,
      data: (json['data'] as List? ?? const [])
          .map((e) => MarketPriceDailyPriceItemResponse.fromJson(
                (e ?? const {}) as Map<String, dynamic>,
              ))
          .toList(),
      errorCode: json['errorCode'] as int?,
    );
  }
}

