import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_pasture/library_pasture_provider.dart';
import 'package:v3_climatica_app/presentation/library/widgets/library_image_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class LibraryPastureScreen extends StatefulWidget {
  final int pastureId;

  const LibraryPastureScreen({super.key, required this.pastureId});

  @override
  State<LibraryPastureScreen> createState() => _LibraryPastureScreenState();
}

class _LibraryPastureScreenState extends State<LibraryPastureScreen>
    with SingleTickerProviderStateMixin {
  late final LibraryPastureProvider provider;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    provider = locator<LibraryPastureProvider>();
    provider.addListener(_providerListener);

    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      provider.pastureId = widget.pastureId;
      await provider.fetchInitialData();
      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;
      _updateSearchConfiguration(l10n);
      setState(() {});
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    if (!mounted) return;

    final l10n = AppLocalizations.of(context)!;

    _updateSearchConfiguration(l10n);
  }

  void _updateSearchConfiguration(AppLocalizations l10n) {}

  void _providerListener() async {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    setState(() {});

    switch (provider.status) {
      case LibraryPastureStateEnum.loaded:
        await notif.hideLoading();
        break;
      case LibraryPastureStateEnum.error:
        await notif.hideLoading();
        notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final appBarTitle = provider.status == LibraryPastureStateEnum.loadingInitialData
        ? ''
        : (provider.selectedPasture?.name ?? '');
    return AnimatedBuilder(
      animation: provider,
      builder: (_, _) {
        return provider.status == LibraryPastureStateEnum.loadingInitialData
            ? const Center(child: CircularProgressIndicator())
            : AppPageWidget(
                appBarTitle: appBarTitle,
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      labelColor: colorScheme.primary,
                      unselectedLabelColor: colorScheme.onSurfaceVariant,
                      labelStyle: AppTextStyles.bodyMedium(),
                      unselectedLabelStyle: AppTextStyles.bodyMedium(),
                      tabs: [
                        Tab(text: l10n.libraryPastureDescriptionTabLabel),
                        Tab(text: l10n.libraryPastureClimateTabLabel),
                        Tab(text: l10n.libraryPastureManagementTabLabel),
                      ],
                    ),
                    ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      children: [
                        LibraryImageWidget(items: provider.buildPastureImages(), actionText: ''),
                        const SizedBox(height: AppSpacing.xxs),
                        Padding(
                          padding: EdgeInsetsGeometry.only(
                            left: AppDimens.paddingBody,
                            right: AppDimens.paddingBody,
                            bottom: AppDimens.paddingBody,
                          ),
                          child: Column(
                            spacing: AppSpacing.xxs,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                provider.selectedPasture?.name ?? '',
                                style: AppTextStyles.bodyLargeBold(),
                              ),
                              Text(
                                '${l10n.libraryPastureClassificationLabel}: ${provider.pastureClassification.name}',
                                style: AppTextStyles.bodyMedium(),
                              ),
                              Text(
                                '${l10n.libraryPastureUseLabel}: ${provider.getPastureUses()}.',
                                style: AppTextStyles.bodyMedium(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
      },
    );
  }
}
