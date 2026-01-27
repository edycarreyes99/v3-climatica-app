import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/market_price/market_price_daily_price_response.dart';
import 'package:v3_climatica_app/data/api/dtos/market_price/market_price_response.dart';

class MarketPriceController {
  final Dio dio;

  MarketPriceController({required this.dio});

  Future<MarketPriceResponse> getMarketPriceByHomologation(
    String homologation,
  ) async {
    try {
      final response = await dio.get(
        '/marketprice/getMarketPriceByHomologation/$homologation',
        options: Options(headers: {'Accept': 'application/json'}),
      );

      return MarketPriceResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to fetch MarketPrice  (HTTP $status): ${error.message}",
      );
    }
  }

  Future<MarketPriceDailyPriceResponse> getCropDailyPrice() async {
    try {
      final response = await dio.get(
        '/marketprice/getCropDailyPrice',
        options: Options(headers: {'Accept': 'application/json'}),
      );

      return MarketPriceDailyPriceResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to fetch MarketPrice (HTTP $status): ${error.message}",
      );
    }
  }
}
