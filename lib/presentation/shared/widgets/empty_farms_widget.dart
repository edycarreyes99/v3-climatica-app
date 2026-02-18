import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm/farm_screen.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class EmptyFarmsWidget extends StatefulWidget {
  final String title;
  final String description;
  final VoidCallback? onFarmAdded;

  const EmptyFarmsWidget({
    super.key,
    required this.title,
    required this.description,
    this.onFarmAdded,
  });

  @override
  State<EmptyFarmsWidget> createState() => _EmptyFarmsWidgetState();
}

class _EmptyFarmsWidgetState extends State<EmptyFarmsWidget> {
  Future<void> _goToFarmScreen(BuildContext context) async {
    final updated = await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => FarmScreen()),
    );

    if (updated != null && updated) {
      await locator<AppBootstrapper>().refreshMainData();
      if (widget.onFarmAdded != null) {
        widget.onFarmAdded!();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(AppSvg.successIllustration),
            const SizedBox(height: AppSpacing.md),
            Text(
              widget.title,
              style: AppTextStyles.bodyLargeBold(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              widget.description,
              style: AppTextStyles.bodyMedium(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
              ),
              onPressed: () => _goToFarmScreen(context),
              child: Text(l10n.forecastScreenAddFarmButton),
            ),
          ],
        ),
      ),
    );
  }
}