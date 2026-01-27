import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/domain/models/market_price_model.dart';
import 'package:v3_climatica_app/domain/services/market_price_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum MarketPriceDetailStatus { idle, loading, loaded, noInternet, noData, error }

class MarketPriceDetailProvider extends ChangeNotifier {
  final MarketPriceService marketPriceService = locator<MarketPriceService>();

  MarketPriceDetailStatus _status = MarketPriceDetailStatus.idle;
  MarketPriceDetailStatus get status => _status;

  List<MarketPriceModel> items = [];

  Future<void> load(String homologation) async {
    _status = MarketPriceDetailStatus.loading;
    items = [];
    notifyListeners();

    try {
      final hasInternet = await NetworkUtil.hasConnection();
      if (!hasInternet) {
        _status = MarketPriceDetailStatus.noInternet;
        notifyListeners();
        return;
      }

      final result =
          await marketPriceService.getMarketPriceByHomologation(homologation);

      if (result == null || result.isEmpty) {
        items = [];
        _status = MarketPriceDetailStatus.noData;
        notifyListeners();
        return;
      }

      items = result;
      _status = MarketPriceDetailStatus.loaded;
      notifyListeners();
    } catch (_) {
      _status = MarketPriceDetailStatus.error;
      notifyListeners();
    }
  }
}
