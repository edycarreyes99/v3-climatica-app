import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/domain/models/onboarding_model.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/domain/services/onboarding_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum OnboardingStatus {
  idle,
  loading,
  loaded,
  skipped,
  noInternet,
  validateError,
  error,
}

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
      if (!await NetworkUtil.hasConnection()) {
        _status = OnboardingStatus.noInternet;
        notifyListeners();
        return;
      }

      UserModel userModel = await userService.getUser();

      bool result = await userService.updateUserInformation(
        userModel.userTypeId,
        UserOnboardingStateEnum.chooseUserType.value,
        resilienceLevelId: userModel.resilienceLevelId,
        resilienceScore: userModel.resilienceScore,
      );

      if (!result) {
        _status = OnboardingStatus.error;
        notifyListeners();
        return;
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
