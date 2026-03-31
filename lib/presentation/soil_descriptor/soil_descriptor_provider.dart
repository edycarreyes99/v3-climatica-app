import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/soil_descriptor_tab_enum.dart';
import 'package:v3_climatica_app/core/providers/user_provider.dart';
import 'package:v3_climatica_app/locator.dart';

class SoilDescriptorProvider extends ChangeNotifier {
  final _userProvider = locator<UserProvider>();

  SoilDescriptorTabEnum _selectedTab = SoilDescriptorTabEnum.locations;
  SoilDescriptorTabEnum get selectedTab => _selectedTab;

  int get userTypeId => _userProvider.currentUser?.userTypeId ?? 0;

  void selectTab(SoilDescriptorTabEnum tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    notifyListeners();
  }
}
