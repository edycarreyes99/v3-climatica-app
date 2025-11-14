import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/user_type_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';

enum UserType { producer, advisorOrPromoter }

class ChooseUserTypeProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final AppLocalizations l10n;
  List<UserTypeModel> userTypes = [];

  ChooseUserTypeProvider({required this.l10n, required BuildContext context}) {
    userTypes = [
      UserTypeModel(
        type: 'Productor',
        description:
            'Si eres un agricultor o te dedicas a la siembra y quieres mejorar tus cultivos',
        imageUrl: 'assets/images/choose_user_type/producer_user_type.png',
      ),
      UserTypeModel(
        type: 'Asesor o Promotor',
        description:
            'Si perteneces a una institución o brindas asesoramiento y recomendaciones a agriculotres',
        imageUrl:
            'assets/images/choose_user_type/advisor_or_promoter_user_type.png',
      ),
    ];
  }
}
