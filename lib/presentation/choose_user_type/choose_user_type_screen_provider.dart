import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/core/enums/loading_status_enum.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/domain/providers/choose_user_type_provider.dart';

class ChooseUserTypeScreenProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final ChooseUserTypeProvider chooseUserTypeProvider;

  LoadingStatusEnum status = LoadingStatusEnum.idle;

  ChooseUserTypeScreenProvider({required this.chooseUserTypeProvider});

  Future<void> updateMyUserType(UserTypeEnum userType) async {
    status = LoadingStatusEnum.loading;
    notifyListeners();
    try {
      await chooseUserTypeProvider.updateMyUserType(userType: userType);

      status = LoadingStatusEnum.loaded;
    } catch (e) {
      status = LoadingStatusEnum.error;
    }

    notifyListeners();
  }
}
