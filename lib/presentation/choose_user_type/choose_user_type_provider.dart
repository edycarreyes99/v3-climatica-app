import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/domain/enum/chose_user_status_enum.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/domain/models/user_type_model.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/domain/services/user_type_service.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/locator.dart';

class ChooseUserTypeProvider extends ChangeNotifier {
  ChoseUserStatusEnum _status = ChoseUserStatusEnum.idle;
  ChoseUserStatusEnum get status => _status;

  bool get isLoading => _status == ChoseUserStatusEnum.loading;

  List<UserTypeModel> userList = [];
  List<Map<String, Object>> viewData = [];

  final userTypeService = locator<UserTypeService>();
  final userService = locator<UserService>();

  Future<void> fetchUserTypeData() async {
    _status = ChoseUserStatusEnum.loading;
    notifyListeners();

    try {
      final userTypeList = await userTypeService.loadUserType();

      userList = userTypeList
          .where((item) => item.userTypeId != UserTypeEnum.unassigned.value)
          .toList();

      _status = ChoseUserStatusEnum.loaded;
    } catch (_) {
      _status = ChoseUserStatusEnum.error;
    }

    notifyListeners();
  }

  Future<bool> updateUserType(int userType) async {
    _status = ChoseUserStatusEnum.loading;
    notifyListeners();

    try {
      bool hasConnection = await NetworkUtil.hasConnection();
      if (!hasConnection) {
        _status = ChoseUserStatusEnum.noInternet;
        notifyListeners();
        return false;
      }

      UserModel user = await userService.getUser();

      bool result = await userService.updateUserInformation(
        userType,
        UserOnboardingStateEnum.interest.value,
        resilienceLevelId: user.resilienceLevelId,
        resilienceScore: user.resilienceScore,
      );

      _status = ChoseUserStatusEnum.loaded;
      notifyListeners();
      return result;
    } catch (e) {
      _status = ChoseUserStatusEnum.error;
      notifyListeners();
      return false;
    }
  }
}
