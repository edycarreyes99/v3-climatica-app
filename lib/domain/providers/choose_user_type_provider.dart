import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/data/api/controllers/user_controller.dart';
import 'package:v3_climatica_app/domain/models/user_type_model.dart';

class ChooseUserTypeProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final UserController userController;
  List<UserTypeModel> userTypes = [];
  bool isLoading = false;

  ChooseUserTypeProvider({required this.userController}) {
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

  Future<bool> updateMyUserType({required UserTypeEnum userType}) async {
    try {
      isLoading = true;
      notifyListeners();

      final response = await userController.updateMyUserType(
        userType: userType,
      );

      if (response.data == null) {
        isLoading = false;
        notifyListeners();
        return false;
      }

      if (response.errorCode != null) {
        isLoading = false;
        notifyListeners();
        return false;
      }

      return response.data ?? false;
    } catch (e) {
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
