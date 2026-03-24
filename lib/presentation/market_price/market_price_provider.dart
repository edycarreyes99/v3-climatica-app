import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/market_price_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum MarketPriceStatus { idle, loading, loaded, noInternet, error }

class MarketPriceProvider extends ChangeNotifier {
  MarketPriceStatus _status = MarketPriceStatus.idle;
  MarketPriceStatus get status => _status;

  List<CropModel> _crops = [];
  List<CropModel> get crops => _crops;

  Future<void> loadCrops() async {
    _status = MarketPriceStatus.loading;
    notifyListeners();

    try {
      final hasInternet = await NetworkUtil.hasConnection();

      if (!hasInternet) {
        _status = MarketPriceStatus.noInternet;
        notifyListeners();
        return;
      }

      final List<String> dailyPriceList =
          await locator<MarketPriceService>().getDailyPriceList();

      final List<CropModel> loadedCrops =
          await locator<CropService>().loadCropMarketPrice();

      _crops = loadedCrops
          .where((crop) => dailyPriceList.contains(crop.homologation))
          .toList();

      _status = MarketPriceStatus.loaded;
    } catch (_) {
      _status = MarketPriceStatus.error;
    }

    notifyListeners();
  }

  void clear() {
    _crops = [];
    _status = MarketPriceStatus.idle;
    notifyListeners();
  }
}
