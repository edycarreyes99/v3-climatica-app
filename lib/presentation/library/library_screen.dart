import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/library_activity_type_enum.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/crop_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/library/livestock_screen.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late final LibraryProvider provider;
  late final MainProvider mainProvider;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();

    provider = locator<LibraryProvider>();
    mainProvider = locator<MainProvider>();

    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);

    provider.addListener(_onProviderChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await provider.fetchInitialData();
      if (!mounted) return;
      _applySelectedTabToProvider();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    provider.removeListener(_onProviderChanged);
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    if (!mounted) return;
    _applySelectedTabToProvider();
    setState(() {});
  }

  void _onProviderChanged() {
    if (!mounted) return;
  }

  void _applySelectedTabToProvider() {
    final selected = _tabController.index == 0
        ? LibraryActivityTypeEnum.crop
        : LibraryActivityTypeEnum.livestock;

    provider.selectedLibraryActivityTypeEnum = selected;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: provider,
      builder: (_, __) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.paddingBody,
              ),
              child: TabGroupWidget<int>(
                showLabel: false,
                labelSpacing: 0,
                scrollable: false,
                initialSelectedValue: _tabController.index,
                onSelectionChange: (value) {
                  _tabController.animateTo(value);
                  _applySelectedTabToProvider();
                  setState(() {});
                },
                children: [
                  TabGroupButtonWidget<int>(
                    label: l10n.libraryCropTabLabel,
                    value: 0,
                    icon: AppIcons.crop,
                  ),
                  TabGroupButtonWidget<int>(
                    label: l10n.libraryLivestockTabLabel,
                    value: 1,
                    icon: AppIcons.livestock,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingBody,
                ),
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: const [CropScreen(), LivestockScreen()],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
          ],
        );
      },
    );
  }
}
