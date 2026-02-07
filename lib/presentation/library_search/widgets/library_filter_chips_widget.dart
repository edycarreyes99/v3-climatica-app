import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/models/library_search_models.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';

class LibraryFilterChipsWidget extends StatelessWidget {
  final LibrarySearchCategory selected;
  final ValueChanged<LibrarySearchCategory> onChanged;

  const LibraryFilterChipsWidget({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  String _label(LibrarySearchCategory c) {
    switch (c) {
      case LibrarySearchCategory.all:
        return 'Todos';
      case LibrarySearchCategory.crops:
        return 'Cultivos';
      case LibrarySearchCategory.livestock:
        return 'Ganado';
      case LibrarySearchCategory.pasture:
        return 'Pastos';
    }
  }

  String? _iconPath(LibrarySearchCategory c) {
    switch (c) {
      case LibrarySearchCategory.all:
        return null;
      case LibrarySearchCategory.crops:
        return AppImages.crop;
      case LibrarySearchCategory.livestock:
        return AppIcons.breed;
      case LibrarySearchCategory.pasture:
        return AppIcons.pasture;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cats = LibrarySearchCategory.values;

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
                if (c == LibrarySearchCategory.all)
                  const Icon(
                    Icons.grid_view_rounded,
                    size: 18,
                    color: Colors.black54,
                  )
                else
                  CachedImageWidget(
                    path: _iconPath(c)!,
                    width: 18,
                    height: 18,
                    fit: BoxFit.contain,
                  ),

                const SizedBox(width: 6),
                Text(_label(c)),
              ],
            ),

            onSelected: (_) => onChanged(c),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemCount: cats.length,
      ),
    );
  }
}
