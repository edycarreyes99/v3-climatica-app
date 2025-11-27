import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/domain/models/onboarding_model.dart';
import 'package:v3_climatica_app/domain/services/onboarding_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

enum OnboardingStatus { idle, loading, loaded, skipped, error }

class OnboardingProvider extends ChangeNotifier {
  OnboardingStatus _status = OnboardingStatus.idle;
  OnboardingStatus get status => _status;

  bool get isLoading => _status == OnboardingStatus.loading;

  List<OnboardingModel> onboardingList = [];
  final onboardingService = locator<OnboardingService>();
  final userService = locator<UserService>();

  List<Map<String, String>> _onboardingData = [];
  List<Map<String, String>> get onboardingData => _onboardingData;

  int _userOnboardingState = UserOnboardingStateEnum.resgister.value;
  int get userOnboardingState => _userOnboardingState;

  Future<void> fetchOnboardingData() async {
    _status = OnboardingStatus.loading;
    notifyListeners();
    try {
      onboardingList = await onboardingService.loadOnboarding();

      _onboardingData = onboardingList.map((item) {
        return {
          'title': item.title,
          'description': item.description,
          'image': item.image,
        };
      }).toList();

      _userOnboardingState = (await userService.getUserOnboardingState())!;

      _status = OnboardingStatus.loaded;
    } catch (e) {
      _status = OnboardingStatus.error;
    }

    notifyListeners();
  }

  Future<void> skipOnboarding() async {
    _status = OnboardingStatus.loading;
    notifyListeners();

    try {
      final prefs = await AuthPreferences.getInstance();
      await prefs.setOmitOnboarding(true);

      if (_userOnboardingState == UserOnboardingStateEnum.resgister.value) {
        userService.updateUserOnboardingState(
          UserOnboardingStateEnum.chooseUserType.value,
        );
        userService.updateUserInformation();
      }

      _status = OnboardingStatus.skipped;
    } catch (_) {
      _status = OnboardingStatus.error;
    }

    notifyListeners();
  }

  void reset() {
    _status = OnboardingStatus.idle;
    notifyListeners();
  }
}
