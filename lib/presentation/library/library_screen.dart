import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/library_activity_type_enum.dart';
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

class LibraryScreenState extends State<LibraryScreen> with SingleTickerProviderStateMixin {
  late final LibraryProvider provider;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    provider = locator<LibraryProvider>();
    provider.addListener(_providerListener);
    _tabController = TabController(length: 2, vsync: this);

    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.fetchInitialData();
    });
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      final l10n = AppLocalizations.of(context)!;
      _updateSearchConfiguration(l10n);
    }
  }

  void _updateSearchConfiguration(AppLocalizations l10n) {
    if (_tabController.index == LibraryActivityTypeEnum.crop.value) {
      provider.selectedLibraryActivityTypeEnum = LibraryActivityTypeEnum.crop;
    } else if (_tabController.index == LibraryActivityTypeEnum.livestock.value) {
      provider.selectedLibraryActivityTypeEnum = LibraryActivityTypeEnum.livestock;
    }
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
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
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: provider,
      builder: (_, _) {
        return Scaffold(
          body: Column(
            children: [
              TabBar(
                controller: _tabController,
                labelColor: colorScheme.primary,
                unselectedLabelColor: colorScheme.onSurfaceVariant,
                labelStyle: theme.textTheme.labelLarge,
                unselectedLabelStyle: theme.textTheme.labelLarge,
                tabs: [
                  Tab(
                    text: l10n.libraryCropTabLabel,
                  ),
                  Tab(
                    text: l10n.libraryLivestockTabLabel,
                  ),
                ],
              ),

              SizedBox(height: AppSpacing.sm),

              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
                  child: TabBarView(
                    controller: _tabController,
                    children: [CropScreen(), LivestockScreen()],
                  ),
                ),
              ),

              SizedBox(height: AppSpacing.xxs),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLibraryTypeIcon(LibraryActivityTypeEnum libraryType, ThemeData theme) {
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
