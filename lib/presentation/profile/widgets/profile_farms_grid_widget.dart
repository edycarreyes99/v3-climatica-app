import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm_form/farm_form_screen.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class ProfileFarmsGrid extends StatelessWidget {
  final List<FarmModel> farms;

  const ProfileFarmsGrid({super.key, required this.farms});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (farms.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.paddingBody),
          child: Center(
            child: Text(
              l10n.profileScreenNoFarm,
              style: AppTextStyles.bodyMedium(),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsetsGeometry.zero,
        child: LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 12.0;
            final itemWidth = (constraints.maxWidth - (spacing * 2)) / 2;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              alignment: WrapAlignment.center,
              children: farms.map((f) {
                final name = f.name.trim();
                final department = (f.departmentName ?? '').trim();
                final latlng =
                    '${f.latitude.toStringAsFixed(4)}, ${f.longitude.toStringAsFixed(4)}';

                return SizedBox(
                  width: itemWidth,
                  child: _FarmCard(
                    title: name,
                    department: department.isEmpty ? '' : department,
                    fallbackLatLng: latlng,
                    onEdit: () {
                      _goToFarmScreen(context, f.farmId);
                    },
                  ),
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }

  Future<void> _goToFarmScreen(BuildContext context, int? farmId) async {
    final updated = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => FarmFormScreen(farmId: farmId)));

    if (updated != null) {
      await locator<AppBootstrapper>().refreshMainData();
    }
  }
}

class _FarmCard extends StatelessWidget {
  final String title;
  final String department;
  final String fallbackLatLng;
  final VoidCallback onEdit;

  const _FarmCard({
    required this.title,
    required this.department,
    required this.fallbackLatLng,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final hasDepartment = department.trim().isNotEmpty;
    final locationText = hasDepartment ? department : fallbackLatLng;

    return Material(
      color: AppColors.cardColor,
      borderRadius: BorderRadius.circular(AppDimens.radius),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(AppDimens.radius),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: AppSpacing.xxs),
              SvgPicture.asset(AppSvg.farm, width: 62, height: 62),
              const SizedBox(height: AppSpacing.xxs),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMediumBold(),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: AppSpacing.xxs),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      hasDepartment
                          ? Icons.location_on_outlined
                          : Icons.my_location,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),

                    Flexible(
                      child: Text(
                        locationText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyMedium(),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xxs),
            ],
          ),
        ),
      ),
    );
  }
}
