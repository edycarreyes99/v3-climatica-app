import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/library_activity_type_enum.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/crop_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/library/livestock_screen.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  LibraryScreenState createState() => LibraryScreenState();
}

class LibraryScreenState extends State<LibraryScreen> {
  late final LibraryProvider provider;

  @override
  void initState() {
    super.initState();
    provider = locator<LibraryProvider>();
    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.fetchInitialData();
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
          child: Column(
            children: [
              SafeArea(
                child: TabGroupWidget<LibraryActivityTypeEnum>(
                  initialSelectedValue: provider.selectedLibraryActivityTypeEnum,
                  children: LibraryActivityTypeEnum.values.map((libraryType) {
                    return TabGroupButtonWidget<LibraryActivityTypeEnum>(
                      label: provider.buildLibraryTypeLabel(libraryType, l10n),
                      value: libraryType,
                      icon: _buildLibraryTypeIcon(libraryType, theme),
                      verticalPadding: 2,
                    );
                  }).toList(),
                  onSelectionChange: (value) {
                    setState(() {
                      provider.selectedLibraryActivityTypeEnum = value;
                    });
                  },
                ),
              ),

              SizedBox(height: AppSpacing.md),

              Expanded(child: _buildLibraryTypeScreen()),

              SizedBox(height: AppSpacing.xxs),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLibraryTypeScreen() {
    switch (provider.selectedLibraryActivityTypeEnum) {
      case LibraryActivityTypeEnum.crop:
        return const CropScreen();
      case LibraryActivityTypeEnum.livestock:
        return const LivestockScreen();
    }
  }

  Widget? _buildLibraryTypeIcon(LibraryActivityTypeEnum libraryType, ThemeData theme) {
    switch (libraryType) {
      case LibraryActivityTypeEnum.crop:
        return SvgPicture.asset(
          AppIcons.crop,
          height: 40,
          colorFilter: ColorFilter.mode(theme.colorScheme.primary, BlendMode.srcIn),
        );
      case LibraryActivityTypeEnum.livestock:
        return SvgPicture.asset(
          AppIcons.livestock,
          height: 40,
          colorFilter: ColorFilter.mode(theme.colorScheme.primary, BlendMode.srcIn),
        );
    }
  }
}
