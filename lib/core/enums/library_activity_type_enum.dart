import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

enum LibraryActivityTypeEnum {
  crop(value: 'crop', iconPath: AppIcons.crop, verticalPadding: AppSpacing.xxs),
  livestock(value: 'livestock', iconPath: AppIcons.livestock, verticalPadding: AppSpacing.xxs);

  final String value;
  final String iconPath;
  final double verticalPadding;

  const LibraryActivityTypeEnum({
    required this.value,
    required this.iconPath,
    required this.verticalPadding,
  });

  Widget buildIcon(BuildContext context) {
    final theme = Theme.of(context);
    return SvgPicture.asset(
      iconPath,
      height: 40,
      colorFilter: ColorFilter.mode(theme.colorScheme.primary, BlendMode.srcIn),
    );
  }
}
