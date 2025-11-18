import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/core/enums/loading_status_enum.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/domain/models/user_type_model.dart';
import 'package:v3_climatica_app/domain/providers/user_provider.dart';

class ChooseUserTypeScreenProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  List<UserTypeModel> userTypes = [];
  final UserProvider chooseUserTypeProvider;

  LoadingStatusEnum status = LoadingStatusEnum.idle;

  ChooseUserTypeScreenProvider({required this.chooseUserTypeProvider}) {
    userTypes = [
      UserTypeModel(
        type: 'Productor',
        description:
            'Si eres un agricultor o te dedicas a la siembra y quieres mejorar tus cultivos',
        imageUrl: 'assets/images/choose_user_type/producer_user_type.png',
        value: UserTypeEnum.producer,
      ),
      UserTypeModel(
        type: 'Asesor o Promotor',
        description:
            'Si perteneces a una institución o brindas asesoramiento y recomendaciones a agriculotres',
        imageUrl:
            'assets/images/choose_user_type/advisor_or_promoter_user_type.png',
        value: UserTypeEnum.advisorOrPromoter,
      ),
    ];
  }

  Future<bool> updateMyUserType(UserTypeEnum userType) async {
    status = LoadingStatusEnum.loading;
    notifyListeners();
    try {
      await chooseUserTypeProvider.updateMyUserType(userType: userType);
      status = LoadingStatusEnum.loaded;
      return true;
    } catch (e) {
      status = LoadingStatusEnum.error;
      return false;
    }

    notifyListeners();
  }
}
