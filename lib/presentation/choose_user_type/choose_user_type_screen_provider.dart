import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/core/enums/loading_status_enum.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/domain/models/user_type_model.dart';
import 'package:v3_climatica_app/domain/providers/user_type_provider.dart';
import 'package:v3_climatica_app/locator.dart';

class ChooseUserTypeScreenProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  List<UserTypeModel> userTypes = [];
  final UserTypeProvider userTypeProvider;

  ChooseUserTypeScreenProvider({required this.userTypeProvider});


  LoadingStatusEnum status = LoadingStatusEnum.idle;
  List<Map<String, Object>> viewData = [];

  Future<void> fetchUserTypeData() async {
    try {
      await userTypeProvider.loadUserTypes();
      userTypes = userTypeProvider.userTypes;

      viewData = userTypes.map((item) {
        return {
          'title': item.type,
          'description': item.description,
          'image': item.imageUrl,
          'value': item.value
        };
      }).toList();
      status = LoadingStatusEnum.loaded;
    }catch(e){
      status = LoadingStatusEnum.error;
      notifyListeners();
    }
  }

  Future<bool> updateMyUserType(UserTypeEnum userType) async {
    status = LoadingStatusEnum.loading;
    notifyListeners();
    try {
      await userTypeProvider.updateMyUserType(userType: userType);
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
