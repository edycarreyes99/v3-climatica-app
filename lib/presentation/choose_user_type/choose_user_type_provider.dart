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
        type: this.l10n.chooseUserTypeProducer,
        description: l10n.chooseUserTypeProducerDescription,
        imageUrl: 'assets/images/choose_user_type/producer_user_type.png',
      ),
      UserTypeModel(
        type: l10n.chooseUserTypeAdvisorOrPromoter,
        description: l10n.chooseUserTypeAdvisorOrPromoterDescription,
        imageUrl:
            'assets/images/choose_user_type/advisor_or_promoter_user_type.png',
      ),
    ];
  }
}
