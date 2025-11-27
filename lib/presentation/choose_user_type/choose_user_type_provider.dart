import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/core/enums/loading_status_enum.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/domain/models/user_type_model.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/domain/services/user_type_service.dart';
import 'package:v3_climatica_app/locator.dart';

class ChooseUserTypeProvider extends ChangeNotifier {
  LoadingStatusEnum _status = LoadingStatusEnum.idle;
  LoadingStatusEnum get status => _status;

  bool get isLoading => _status == LoadingStatusEnum.loading;

  List<UserTypeModel> userList = [];
  List<Map<String, Object>> viewData = [];

  final userTypeService = locator<UserTypeService>();
  final userService = locator<UserService>();

  Future<void> fetchUserTypeData() async {
    _status = LoadingStatusEnum.loading;
    notifyListeners();

    try {
      final userTypeList = await userTypeService.loadUserType();

      userList = userTypeList
          .where((item) => item.userTypeId != UserTypeEnum.unassigned.value)
          .toList();

      _status = LoadingStatusEnum.loaded;
    } catch (_) {
      _status = LoadingStatusEnum.error;
    }

    notifyListeners();
  }

  Future<bool> updateUserType(int userType) async {
    _status = LoadingStatusEnum.loading;
    notifyListeners();

    try {
      //Update to interest screen
      bool resultOnboardingState = await userService.updateUserOnboardingState(
        UserOnboardingStateEnum.interest.value,
      );

      if (!resultOnboardingState) {
        _status = LoadingStatusEnum.error;
        notifyListeners();
        return false;
      }

      final result = await userService.updateUserType(userType);

      await userService.updateUserInformation();

      _status = LoadingStatusEnum.loaded;
      notifyListeners();
      return result;
    } catch (e) {
      _status = LoadingStatusEnum.error;
      notifyListeners();
      return false;
    }
  }

  void reset() {
    _status = LoadingStatusEnum.idle;
    notifyListeners();
  }
}
