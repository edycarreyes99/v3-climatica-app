import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/library_item_type_enum.dart';
import 'package:v3_climatica_app/core/enums/library_route_type_enum.dart';
import 'package:v3_climatica_app/core/services/library_navigation_service.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/models/library_search_models.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_crop/library_crop_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_disease_crop/library_disease_crop_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock/library_livestock_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock_disease/library_livestock_disease_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock_parasite/library_livestock_parasite_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_pest/library_pest_screen.dart';
import 'package:v3_climatica_app/presentation/library_search/widgets/library_filter_chips_widget.dart';
import 'package:v3_climatica_app/presentation/library_search/widgets/library_search_app_bar_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/no_data_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

import 'library_search_provider.dart';

class LibrarySearchScreen extends StatefulWidget {
  const LibrarySearchScreen({super.key});

  @override
  State<LibrarySearchScreen> createState() => _LibrarySearchScreenState();
}

class _LibrarySearchScreenState extends State<LibrarySearchScreen> {
  late final LibrarySearchProvider provider;

  final FocusNode _searchFocus = FocusNode();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final Map<String, GlobalKey> _headerKeys = {};
  final GlobalKey _pinnedKey = GlobalKey();

  String _currentLetter = '';
  bool _hideTopListHeader = true;
  bool _isSwitching = false;

  static const double _pinnedHeaderHeight = 34;
  static const double _hysteresis = 14;

  bool _scheduled = false;
  String? _pendingLetter;
  bool? _pendingHide;

  @override
  void initState() {
    super.initState();
    provider = locator<LibrarySearchProvider>();
    provider.load();

    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchFocus.dispose();
    _searchController.dispose();
    provider.dispose();
    super.dispose();
  }

  void _handleNavigation(LibrarySearchItem item) {
    final nav = locator<LibraryNavigationService>();

    final (routeType, screen) = switch (item.type) {
      LibraryItemTypeEnum.crop => (
        LibraryRouteTypeEnum.crop,
        LibraryCropScreen(cropId: item.id),
      ),
      LibraryItemTypeEnum.pest => (
        LibraryRouteTypeEnum.pest,
        LibraryPestScreen(pestId: item.id),
      ),
      LibraryItemTypeEnum.diseaseCrop => (
        LibraryRouteTypeEnum.diseaseCrop,
        LibraryDiseaseCropScreen(diseaseCropId: item.id),
      ),
      LibraryItemTypeEnum.livestock => (
        LibraryRouteTypeEnum.livestock,
        LibraryLivestockScreen(livestockId: item.id),
      ),
      LibraryItemTypeEnum.parasite => (
        LibraryRouteTypeEnum.parasite,
        LibraryLivestockParasiteScreen(parasiteLivestockId: item.id),
      ),
      LibraryItemTypeEnum.diseaseLivestock => (
        LibraryRouteTypeEnum.diseaseLivestock,
        LibraryLivestockDiseaseScreen(diseaseLivestockId: item.id),
      ),
      LibraryItemTypeEnum.pasture => (
        LibraryRouteTypeEnum.pasture,
        const Placeholder(),
      ),
    };

    nav.openFromSearchReplaceSearch(context, type: routeType, screen: screen);
  }

  String _iconFor(LibraryItemTypeEnum t) {
    switch (t) {
      case LibraryItemTypeEnum.crop:
        return AppImages.crop;
      case LibraryItemTypeEnum.pest:
        return AppImages.pest;
      case LibraryItemTypeEnum.diseaseCrop:
        return AppImages.diseaseCrop;

      case LibraryItemTypeEnum.livestock:
        return AppIcons.breed;
      case LibraryItemTypeEnum.parasite:
        return AppIcons.parasite;
      case LibraryItemTypeEnum.diseaseLivestock:
        return AppIcons.disease;

      case LibraryItemTypeEnum.pasture:
        return AppIcons.pasture;
    }
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.jumpTo(0);
  }

  double _pinnedBottomY() {
    final ctx = _pinnedKey.currentContext;
    if (ctx == null) {
      return MediaQuery.of(context).padding.top + _pinnedHeaderHeight;
    }
    final ro = ctx.findRenderObject();
    if (ro is! RenderBox) {
      return MediaQuery.of(context).padding.top + _pinnedHeaderHeight;
    }
    final dy = ro.localToGlobal(Offset.zero).dy;
    return dy + ro.size.height;
  }

  void _initLetter() {
    if (!mounted) return;
    final keys = provider.sectionKeys;
    if (keys.isEmpty) return;

    setState(() {
      _currentLetter = keys.first;
      _hideTopListHeader = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  void _resetAfterDataChange() {
    if (!mounted) return;

    _isSwitching = true;
    _pendingLetter = null;
    _pendingHide = null;

    setState(() {
      _currentLetter = '';
      _hideTopListHeader = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _scrollToTop();
      _initLetter();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _isSwitching = false;
        _onScroll();
      });
    });
  }

  void _onScroll() {
    if (!mounted) return;
    if (provider.sectionKeys.isEmpty) return;
    if (_currentLetter.isEmpty) return;

    final topLimit = _pinnedBottomY();

    String? candidate;
    double bestDy = double.negativeInfinity;
    bool foundAny = false;

    for (final k in provider.sectionKeys) {
      final key = _headerKeys[k];
      final ctx = key?.currentContext;
      if (ctx == null) continue;

      final ro = ctx.findRenderObject();
      if (ro is! RenderBox) continue;

      final dy = ro.localToGlobal(Offset.zero).dy;
      foundAny = true;

      if (dy <= topLimit + _hysteresis && dy > bestDy) {
        bestDy = dy;
        candidate = k;
      }
    }

    candidate ??= _currentLetter;

    bool hideTopHeader = false;
    final currentKey = _headerKeys[candidate];
    final currentCtx = currentKey?.currentContext;
    if (currentCtx != null) {
      final ro = currentCtx.findRenderObject();
      if (ro is RenderBox) {
        final dy = ro.localToGlobal(Offset.zero).dy;
        hideTopHeader = dy <= topLimit + _hysteresis;
      }
    }

    if (!foundAny) hideTopHeader = _hideTopListHeader;

    final nextLetter = candidate;
    final nextHide = hideTopHeader;

    if (nextLetter == _currentLetter && nextHide == _hideTopListHeader) return;

    _pendingLetter = nextLetter;
    _pendingHide = nextHide;

    if (_scheduled) return;
    _scheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted) return;

      final pl = _pendingLetter;
      final ph = _pendingHide;
      if (pl == null || ph == null) return;
      if (pl == _currentLetter && ph == _hideTopListHeader) return;

      setState(() {
        _currentLetter = pl;
        _hideTopListHeader = ph;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: provider,
      builder: (_, __) {
        return AppPageWidget(
          scroll: false,
          padding: EdgeInsets.zero,
          customAppBar: LibrarySearchAppBarWidget(
            hintText: l10n.librarySearchScreenSearchHint,
            controller: _searchController,
            focusNode: _searchFocus,
            onChanged: (q) {
              provider.setQuery(q);
              _resetAfterDataChange();
            },
            onBackAction: () => Navigator.of(context).pop(),
          ),
          child: _buildBody(l10n),
        );
      },
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (provider.status == LibrarySearchStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.status == LibrarySearchStatus.error) {
      return NoDataWidget(
        title: l10n.librarySearchScreenErrorTitle,
        message: l10n.librarySearchScreenErrorMessage,
        messageRetry: l10n.librarySearchScreenRetry,
        onRetry: null,
        showIcon: false,
      );
    }

    final keys = provider.sectionKeys;

    _headerKeys.removeWhere((k, _) => !keys.contains(k));
    for (final k in keys) {
      _headerKeys.putIfAbsent(k, () => GlobalKey());
    }

    if (keys.isNotEmpty &&
        _currentLetter.isNotEmpty &&
        !keys.contains(_currentLetter)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _initLetter());
    }

    if (_currentLetter.isEmpty && keys.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _initLetter());
    }

    return Column(
      children: [
        const SizedBox(height: AppSpacing.xs),
        LibraryFilterChipsWidget(
          selected: provider.selectedCategory,
          onChanged: (c) {
            if (c == provider.selectedCategory) return;

            provider.setCategory(c);
            _resetAfterDataChange();
          },
        ),
        Expanded(
          child: provider.results.isEmpty
              ? NoDataWidget(
                  title: '',
                  message: l10n.librarySearchScreenEmptyMessage,
                  messageRetry: l10n.librarySearchScreenClearSearch,
                  onRetry: () {
                    provider.clearQuery();
                    _searchController.clear();
                    FocusScope.of(context).unfocus();
                    _resetAfterDataChange();
                  },
                  showIcon: false,
                )
              : CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _PinnedLetterHeader(
                        keyForMeasure: _pinnedKey,
                        letter: _currentLetter,
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildListDelegate([
                        for (final k in keys) ...[
                          _AlphaHeader(
                            key: _headerKeys[k],
                            letter: k,
                            hidden:
                                (_isSwitching && k == keys.first) ||
                                (_hideTopListHeader && k == _currentLetter),
                          ),
                          ...provider.sections[k]!.map((item) {
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.paddingBody,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: AppColors.cardColor,
                                child: CachedImageWidget(
                                  path: _iconFor(item.type),
                                  width: 20,
                                  height: 20,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              title: Text(
                                item.title,
                                style: AppTextStyles.bodyMedium(),
                              ),
                              subtitle: item.subtitle == null
                                  ? null
                                  : Text(
                                      item.subtitle!,
                                      style: AppTextStyles.bodyMedium(),
                                    ),
                              onTap: () => _handleNavigation(item),
                            );
                          }),
                        ],
                        const SizedBox(height: AppSpacing.xs),
                      ]),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _PinnedLetterHeader extends SliverPersistentHeaderDelegate {
  final String letter;
  final GlobalKey keyForMeasure;

  _PinnedLetterHeader({required this.letter, required this.keyForMeasure});

  @override
  double get minExtent => _LibrarySearchScreenState._pinnedHeaderHeight;

  @override
  double get maxExtent => _LibrarySearchScreenState._pinnedHeaderHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      key: keyForMeasure,
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
      alignment: Alignment.centerLeft,
      child: Text(letter, style: AppTextStyles.bodyMediumBold()),
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedLetterHeader oldDelegate) {
    return oldDelegate.letter != letter;
  }
}

class _AlphaHeader extends StatelessWidget {
  final String letter;
  final bool hidden;

  const _AlphaHeader({super.key, required this.letter, required this.hidden});

  @override
  Widget build(BuildContext context) {
    if (hidden) return const SizedBox.shrink();

    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.paddingBody,
          vertical: AppSpacing.xs,
        ),
        child: Text(letter, style: AppTextStyles.bodyMediumBold()),
      ),
    );
  }
}
