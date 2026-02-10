import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

import 'farm_selector_provider.dart';

class FarmSelectorScreen extends StatefulWidget {
  final bool showBackButton;

  const FarmSelectorScreen({super.key, this.showBackButton = true});

  @override
  State<FarmSelectorScreen> createState() => _FarmSelectorScreenState();
}

class _FarmSelectorScreenState extends State<FarmSelectorScreen> {
  String query = '';

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  late final FarmSelectorProvider provider;

  @override
  void initState() {
    super.initState();

    provider = locator<FarmSelectorProvider>();
    provider.addListener(_providerListener);
    provider.loadFarms();
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = notif.l10n;

    switch (provider.status) {
      case FarmSelectorStatus.loading:
        notif.showLoading();
        break;

      case FarmSelectorStatus.loaded:
        notif.hideLoading();
        break;

      case FarmSelectorStatus.error:
        notif.hideLoading();
        notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
        break;

      default:
        break;
    }
  }

  void _selectFarm(int farmId) {
    Navigator.of(context).pop(farmId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: provider,
      builder: (_, __) {
        final q = query.toLowerCase().trim();

        final farmsFiltered = provider.farms.where((f) {
          final name = f.name.toLowerCase();
          if (q.isEmpty) return true;
          return name.contains(q);
        }).toList();

        return AppPageWidget(
          scroll: false,
          padding: EdgeInsets.zero,
          showBackButton: widget.showBackButton,
          appBarTitle: l10n.farmScreenSelectorTitle,
          enableSearch: true,
          searchHintText: l10n.farmScreenSelectorSearchText,
          searchController: _searchController,
          searchFocusNode: _searchFocusNode,
          onSearchChanged: (value) => setState(() => query = value),
          onSearchClosed: () {
            setState(() => query = '');
            _searchController.clear();
            FocusScope.of(context).unfocus();
          },
          footerHeight: 0,
          footerPadding: EdgeInsets.zero,
          footer: const SizedBox.shrink(),

          child: farmsFiltered.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimens.paddingBody),
                    child: Text(
                      l10n.itemsNotFound,
                      style: AppTextStyles.bodyMedium(),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppDimens.paddingBody),
                  itemCount: farmsFiltered.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.xs),
                  itemBuilder: (_, i) {
                    final farm = farmsFiltered[i];
                    return _FarmSelectorCard(
                      farm: farm,
                      onTap: () => _selectFarm(farm.farmId),
                    );
                  },
                ),
        );
      },
    );
  }
}

class _FarmSelectorCard extends StatelessWidget {
  final FarmModel farm;
  final VoidCallback onTap;

  const _FarmSelectorCard({required this.farm, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final name = farm.name.trim();
    final department = (farm.departmentName ?? '').trim();

    final latlng =
        '${farm.latitude.toStringAsFixed(4)}, ${farm.longitude.toStringAsFixed(4)}';

    final locationText = department.isNotEmpty ? department : latlng;

    final landTenureText = latlng;

    final hasDepartment = department.isNotEmpty;

    return Material(
      color: AppColors.cardColor,
      borderRadius: BorderRadius.circular(AppDimens.radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimens.radius),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 62,
                height: 62,
                alignment: Alignment.center,
                child: SvgPicture.asset(AppSvg.farm, width: 56, height: 56),
              ),

              const SizedBox(width: AppSpacing.xs),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMediumBold(),
                    ),

                    const SizedBox(height: AppSpacing.xxs),

                    Row(
                      children: [
                        Icon(
                          hasDepartment
                              ? Icons.location_on_outlined
                              : Icons.my_location,
                          size: AppDimens.iconSize,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Expanded(
                          child: Text(
                            locationText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodyMedium()
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.xxs),

                    Row(
                      children: [
                        Icon(
                          Icons.map_outlined,
                          size: AppDimens.iconSize,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Expanded(
                          child: Text(
                            landTenureText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodyMedium(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: AppSpacing.xxs),
            ],
          ),
        ),
      ),
    );
  }
}
