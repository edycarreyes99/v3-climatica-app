import 'package:flutter/material.dart';

enum RiskScoreResultStatusEnum { idle, loading, loaded, error }

class RiskScoreResultProvider extends ChangeNotifier {
  RiskScoreResultStatusEnum _status = RiskScoreResultStatusEnum.idle;
  RiskScoreResultStatusEnum get status => _status;

  int _selectedTabIndex = 0;
  int get selectedTabIndex => _selectedTabIndex;

  void selectTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void reset() {
    _status = RiskScoreResultStatusEnum.idle;
    _selectedTabIndex = 0;
  }

  Future<void> calculate() async {
    _status = RiskScoreResultStatusEnum.loading;
    notifyListeners();

    try {
      // Logic for calculating/fetching results would go here
      await Future.delayed(const Duration(seconds: 1)); // Simulate API call
      _status = RiskScoreResultStatusEnum.loaded;
    } catch (e) {
      debugPrint('Error calculating risk score: $e');
      _status = RiskScoreResultStatusEnum.error;
    } finally {
      notifyListeners();
    }
  }
}
