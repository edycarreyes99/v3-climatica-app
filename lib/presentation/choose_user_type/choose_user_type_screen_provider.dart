import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/core/enums/loading_status_enum.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/domain/models/user_type_model.dart';
import 'package:v3_climatica_app/domain/providers/user_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_type_provider.dart';
import 'package:v3_climatica_app/locator.dart';

class ChooseUserTypeScreenProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  List<UserTypeModel> userTypes = [];

  LoadingStatusEnum status = LoadingStatusEnum.idle;
  List<Map<String, Object>> viewData = [];

  final userTypeProvider = locator<UserTypeProvider>();
  final userProvider = locator<UserProvider>();

  Future<void> fetchUserTypeData() async {
    try {
      await userTypeProvider.loadUserTypes();

      userTypes = userTypeProvider.userTypeList
          .where((item) => item.userTypeId != UserTypeEnum.unassigned.value)
          .toList();

      viewData = userTypes.map((item) {
        return {
          'name': item.name,
          'description': item.description,
          'imageUrl': item.imageUrl,
          'value': item.userTypeId,
        };
      }).toList();

      //print(  viewData);
      status = LoadingStatusEnum.loaded;
      notifyListeners();
    } catch (e) {
      status = LoadingStatusEnum.error;
      notifyListeners();
    }
  }

  Future<bool> updateMyUserType(int userType) async {
    status = LoadingStatusEnum.loading;
    notifyListeners();

    try {
      print(userType);
      await userProvider.updateMyUserType(userTypeId: userType);
      status = LoadingStatusEnum.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      status = LoadingStatusEnum.error;
      notifyListeners();
      return false;
    }
  }
}
