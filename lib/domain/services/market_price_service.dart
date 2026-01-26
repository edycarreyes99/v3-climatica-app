import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/core/enums/market_price_error_code_enum.dart';
import 'package:v3_climatica_app/data/api/controllers/market_price_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/market_price/market_price_daily_price_response.dart';
import 'package:v3_climatica_app/data/api/dtos/market_price/market_price_response.dart';
import 'package:v3_climatica_app/domain/models/market_price_daily_price_model.dart';
import 'package:v3_climatica_app/domain/models/market_price_model.dart';

class MarketPriceService extends ChangeNotifier {
  final MarketPriceController marketPriceController;

  MarketPriceService({required this.marketPriceController});

  Future<List<MarketPriceModel>?> getMarketPriceByHomologation(
    String code,
  ) async {
    try {
      final MarketPriceResponse response = await marketPriceController
          .getMarketPriceByHomologation(code);

      if (!response.success) {
        throw Exception();
      }

      if (response.errorCode != null &&
          response.errorCode ==
              MarketPriceErrorCodeEnum.noDataMarketPrice.value) {
        return null;
      }

      final List<MarketPriceModel> list = response.data!.map((dto) {
        return MarketPriceModel(
          name: dto.name,
          code: dto.code,
          presentation: dto.presentation,
          measure: dto.measure,
          marketDate: dto.marketDate.map((d) {
            return MarketPriceDateModel(
              createdAt: _normalizeDate(d.createdAt),
              variantData: d.variantData.map((v) {
                return MarketPriceItemModel(market: v.market, price: v.price);
              }).toList(),
            );
          }).toList(),
        );
      }).toList();
      //sort for date descending
      for (final item in list) {
        item.marketDate.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
      return list;
    } catch (error) {
      rethrow;
    }
  }

  Future<List<MarketPriceDailyPriceModel>> getDailyPriceList() async {
    final MarketPriceDailyPriceResponse response = await marketPriceController
        .getCropDailyPrice();

    if (!response.success) {
      throw Exception();
    }

    final List<MarketPriceDailyPriceModel> list = response.data.map((crop) {
      return MarketPriceDailyPriceModel(
        code: crop.code,
        name: crop.name,
        variants: crop.variants.map((v) {
          return MarketPriceDailyPriceVariantModel(
            presentation: v.presentation,
            measure: v.measure,
            variantData: v.variantData.map((p) {
              return MarketPriceDailyPriceItemModel(
                market: p.market,
                price: p.price,
              );
            }).toList(),
          );
        }).toList(),
      );
    }).toList();
    return list;
  }

  String _normalizeDate(String value) {
    if (value.length >= 10) return value.substring(0, 10);
    return value;
  }
}
