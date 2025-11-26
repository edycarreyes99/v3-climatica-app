import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/core/enums/loading_status_enum.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_enum.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/domain/models/user_type_model.dart';
import 'package:v3_climatica_app/domain/providers/user_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_type_provider.dart';
import 'package:v3_climatica_app/locator.dart';

class ChooseUserTypeScreenProvider extends ChangeNotifier {
  LoadingStatusEnum _status = LoadingStatusEnum.idle;
  LoadingStatusEnum get status => _status;

  bool get isLoading => _status == LoadingStatusEnum.loading;

  List<UserTypeModel> userList = [];
  List<Map<String, Object>> viewData = [];

  final userTypeProvider = locator<UserTypeProvider>();
  final userProvider = locator<UserProvider>();

  Future<void> fetchUserTypeData() async {
    _status = LoadingStatusEnum.loading;
    notifyListeners();

    try {
      await userTypeProvider.loadUserTypes();

      userList = userTypeProvider.userTypeList
          .where((item) => item.userTypeId != UserTypeEnum.unassigned.value)
          .toList();

      _status = LoadingStatusEnum.loaded;
    } catch (_) {
      _status = LoadingStatusEnum.error;
    }

    notifyListeners();
  }

  Future<bool> updateMyUserType(int userType) async {
    _status = LoadingStatusEnum.loading;
    notifyListeners();

    try {
      
      //Update to interest screen
      await userProvider.updateUserOnboardingState(
        UserOnboardingStepEnum.interest.value,
      );

      final result = await userProvider.updateMyUserType(userTypeId: userType);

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
