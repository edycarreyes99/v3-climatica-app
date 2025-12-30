import 'package:v3_climatica_app/core/constants/app_assets.dart';

enum LivestockSectionEnum {
  breed(value: 'breeds', iconPath: AppIcons.breed),
  pastures(value: 'pastures', iconPath: AppIcons.pasture),
  parasites(value: 'parasites', iconPath: AppIcons.parasite),
  diseases(value: 'diseases', iconPath: AppIcons.disease);

  final String value;
  final String iconPath;

  const LivestockSectionEnum({required this.value, required this.iconPath});
}
