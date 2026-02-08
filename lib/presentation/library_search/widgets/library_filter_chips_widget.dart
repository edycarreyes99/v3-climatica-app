import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/library_search_category_enum.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class LibraryFilterChipsWidget extends StatelessWidget {
  final LibrarySearchCategoryEnum selected;
  final ValueChanged<LibrarySearchCategoryEnum> onChanged;

  const LibraryFilterChipsWidget({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  String _label(AppLocalizations l10n, LibrarySearchCategoryEnum c) {
    switch (c) {
      case LibrarySearchCategoryEnum.all:
        return l10n.librarySearchScreenFilterAll;
      case LibrarySearchCategoryEnum.crops:
        return l10n.librarySearchScreenFilterCrops;
      case LibrarySearchCategoryEnum.livestock:
        return l10n.librarySearchScreenFilterLivestock;
      case LibrarySearchCategoryEnum.pasture:
        return l10n.librarySearchScreenFilterPasture;
    }
  }

  String? _iconPath(LibrarySearchCategoryEnum c) {
    switch (c) {
      case LibrarySearchCategoryEnum.all:
        return null;
      case LibrarySearchCategoryEnum.crops:
        return AppImages.crop;
      case LibrarySearchCategoryEnum.livestock:
        return AppIcons.breed;
      case LibrarySearchCategoryEnum.pasture:
        return AppIcons.pasture;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cats = LibrarySearchCategoryEnum.values;

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (_, i) {
          final c = cats[i];
          final isSelected = c == selected;

          return FilterChip(
            selectedColor: AppColors.cardColor,
            selected: isSelected,
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (c == LibrarySearchCategoryEnum.all)
                  const Icon(
                    Icons.grid_view_rounded,
                    size: AppDimens.iconSize,
                    color: Colors.black54,
                  )
                else
                  CachedImageWidget(
                    path: _iconPath(c)!,
                    width: AppDimens.iconSize,
                    height: AppDimens.iconSize,
                    fit: BoxFit.contain,
                  ),
                const SizedBox(width: 6),
                Text(_label(l10n, c)),
              ],
            ),
            onSelected: (_) {
              if (c == selected) return; 
              onChanged(c);
            },
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.xs),
        itemCount: cats.length,
      ),
    );
  }
}
