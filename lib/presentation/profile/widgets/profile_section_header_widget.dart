import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class ProfileSectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final String actionText;
  final VoidCallback onAction;

  const ProfileSectionHeader({
    super.key,
    required this.title,
    required this.count,
    required this.actionText,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$title ($count)',
              style: AppTextStyles.bodyMediumBold(),
            ),
          ),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 0),
              minimumSize: Size.zero, 
            ),
            child: Text(
              actionText,
              style: AppTextStyles.bodyMedium(color: AppColors.orange),
            ),
          ),
        ],
      ),
    );
  }
}
