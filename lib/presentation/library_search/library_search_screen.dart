import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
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

  @override
  void initState() {
    super.initState();
    provider = locator<LibrarySearchProvider>();
    provider.load();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchFocus.dispose();
    _searchController.dispose();
    provider.dispose();
    super.dispose();
  }

  void _handleNavigation(LibrarySearchItem item) {
    switch (item.type) {
      case LibraryItemType.crop:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => LibraryCropScreen(cropId: item.id)),
        );
        break;

      case LibraryItemType.pest:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => LibraryPestScreen(pestId: item.id)),
        );
        break;

      case LibraryItemType.diseaseCrop:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => LibraryDiseaseCropScreen(diseaseCropId: item.id),
          ),
        );
        break;

      case LibraryItemType.livestock:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => LibraryLivestockScreen(livestockId: item.id),
          ),
        );
        break;

      case LibraryItemType.parasite:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                LibraryLivestockParasiteScreen(parasiteLivestockId: item.id),
          ),
        );
        break;

      case LibraryItemType.diseaseLivestock:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                LibraryLivestockDiseaseScreen(diseaseLivestockId: item.id),
          ),
        );
        break;

      case LibraryItemType.pasture:
        // TODO: call to pasture library screen
        break;
    }
  }

  String _iconFor(LibraryItemType t) {
    switch (t) {
      case LibraryItemType.crop:
        return AppImages.crop;
      case LibraryItemType.pest:
        return AppImages.pest;
      case LibraryItemType.diseaseCrop:
        return AppImages.diseaseCrop;

      case LibraryItemType.livestock:
        return AppIcons.breed;
      case LibraryItemType.parasite:
        return AppIcons.parasite;
      case LibraryItemType.diseaseLivestock:
        return AppIcons.disease;

      case LibraryItemType.pasture:
        return AppIcons.pasture;
    }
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
            onChanged: provider.setQuery,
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
        onRetry: provider.load,
      );
    }

    return Column(
      children: [
        const SizedBox(height: 8),

        LibraryFilterChipsWidget(
          selected: provider.selectedCategory,
          onChanged: provider.setCategory,
        ),

        const SizedBox(height: 8),

        Expanded(
          child: provider.results.isEmpty
              ? NoDataWidget(
                  title: l10n.librarySearchScreenEmptyTitle,
                  message: l10n.librarySearchScreenEmptyMessage,
                  messageRetry: l10n.librarySearchScreenClearSearch,
                  onRetry: () {
                    provider.clearQuery();
                    _searchController.clear();
                    FocusScope.of(context).unfocus();
                  },
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemBuilder: (_, i) {
                    final item = provider.results[i];

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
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
                      title: Text(item.title),
                      subtitle: item.subtitle == null
                          ? null
                          : Text(item.subtitle!),
                      onTap: () => _handleNavigation(item),
                    );
                  },
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.08),
                  ),
                  itemCount: provider.results.length,
                ),
        ),
      ],
    );
  }
}
