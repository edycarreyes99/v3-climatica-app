import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class ProfileFarmsGrid extends StatelessWidget {
  final List<FarmModel> farms;

  const ProfileFarmsGrid({super.key, required this.farms});

  @override
  Widget build(BuildContext context) {
    if (farms.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.paddingBody),
          child: Center(
            child: Text(
              'Aún no tienes parcelas',
              style: AppTextStyles.bodyMedium(),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return SliverGrid(
      delegate: SliverChildBuilderDelegate((context, index) {
        final f = farms[index];

        final name = (f.name).trim();
        final department = (f.departmentName ?? '').trim();

        return _FarmCard(
          title: name,
          department: department.isEmpty ? '' : department,
          onEdit: () {
            // Go to edit farm
          },
        );
      }, childCount: farms.length),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.86, 
      ),
    );
  }
}

class _FarmCard extends StatelessWidget {
  final String title;
  final String department;
  final VoidCallback onEdit;

  const _FarmCard({
    required this.title,
    required this.department,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset(AppSvg.farm, width: 60, height: 60),

          const SizedBox(height: AppSpacing.sm),

          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyLargeBold(),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 6),

          if (department.isNotEmpty)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  department,
                  style: AppTextStyles.bodyMedium().copyWith(
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),

          const SizedBox(
            height: AppSpacing.sm,
          )
        ],
      ),
    );
  }
}
