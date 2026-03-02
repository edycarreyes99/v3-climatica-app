import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/bottom_navigation_enum.dart';

class NavigationProvider extends ChangeNotifier {
  BottomNavigationEnum selection = BottomNavigationEnum.home;

  int get currentIndex => selection.index;

  void setIndex(int index) {
    final next = BottomNavigationEnum.values[index];
    if (selection == next) return;
    selection = next;
    notifyListeners();
  }

  void setSelection(BottomNavigationEnum value) {
    if (selection == value) return;
    selection = value;
    notifyListeners();
  }

  bool get isForecastVisible => selection == BottomNavigationEnum.forecast;
}
