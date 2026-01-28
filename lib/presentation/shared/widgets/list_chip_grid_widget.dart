import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_chip_grid_model.dart';

class ListChipGridWidget extends StatelessWidget {
  final List<ItemChipGridModel> items;

  /// Si es true muestra la X para remover (requiere onRemove)
  final bool showClose;

  /// Tap en el chip completo (opcional)
  final Function(ItemChipGridModel)? onTap;

  /// Tap en el close (opcional)
  final Function(ItemChipGridModel)? onRemove;

  final double imageSize;
  final double spacing;
  final double runSpacing;
  final EdgeInsets padding;

  const ListChipGridWidget({
    super.key,
    required this.items,
    this.showClose = false,
    this.onTap,
    this.onRemove,
    this.imageSize = 22,
    this.spacing = 8,
    this.runSpacing = 8,
    this.padding = const EdgeInsets.symmetric(horizontal: 0),
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);

    return Padding(
      padding: padding,
      child: Wrap(
        spacing: spacing,
        runSpacing: runSpacing,
        children: items.map((item) {
          return _ChipItem(
            item: item,
            theme: theme,
            showClose: showClose,
            onTap: onTap,
            onRemove: onRemove,
            imageSize: imageSize,
          );
        }).toList(),
      ),
    );
  }
}

class _ChipItem extends StatelessWidget {
  final ItemChipGridModel item;
  final ThemeData theme;
  final bool showClose;
  final Function(ItemChipGridModel)? onTap;
  final Function(ItemChipGridModel)? onRemove;
  final double imageSize;

  const _ChipItem({
    required this.item,
    required this.theme,
    required this.showClose,
    required this.onTap,
    required this.onRemove,
    required this.imageSize,
  });

  @override
  Widget build(BuildContext context) {
    final canRemove = showClose && onRemove != null;

    return Material(
      color: theme.colorScheme.surface,
      elevation: 0,
      shape: StadiumBorder(
        side: BorderSide(
          color: theme.colorScheme.primary.withAlpha(40),
        ),
      ),
      child: InkWell(
        onTap: onTap != null ? () => onTap!(item) : null,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: imageSize,
                height: imageSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.shade200,
                ),
                clipBehavior: Clip.hardEdge,
                child: CachedImageWidget(
                  path: item.imageUrl,
                  fit: BoxFit.cover,
                  svgScale: 0.75,
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 170),
                child: Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (canRemove) ...[
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => onRemove!(item),
                  behavior: HitTestBehavior.opaque,
                  child: const Icon(
                    Icons.close,
                    size: 18,
                    color: Colors.grey,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
