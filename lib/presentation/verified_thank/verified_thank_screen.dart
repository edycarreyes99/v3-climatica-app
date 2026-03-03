import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:v3_climatica_app/core/constants/app_animations.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class VerifiedThankScreen extends StatelessWidget {
  final String title;
  final VoidCallback onDone;

  const VerifiedThankScreen({
    super.key,
    required this.title,
    required this.onDone,
  });

@override
Widget build(BuildContext context) {
  return AppPageWidget(
    scroll: false,
    showAppBar: false,
    showBackButton: false,
    padding: EdgeInsets.zero,
    child: SafeArea(
      top: false,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.xl),

            Lottie.asset(
              AppAnimations.animationSms,
              width: 150,
              height: 150,
              repeat: false,
              onLoaded: (composition) {
                Future.delayed(composition.duration, onDone);
              },
            ),

            const SizedBox(height: AppSpacing.lg),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.paddingBody,
              ),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.titleLargeBold(),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

}
