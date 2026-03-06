import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class AchievementHorizontalListWidget extends StatelessWidget {
  final List<ItemHorizontalModel> items;
  final Function(ItemHorizontalModel)? onTap;

  final double iconSize;
  final double itemWidth;
  final double horizontalPadding;
  final double spacing;

  const AchievementHorizontalListWidget({
    super.key,
    required this.items,
    this.onTap,
    this.iconSize = 64,
    this.itemWidth = 100,
    this.horizontalPadding = 16,
    this.spacing = 20,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < items.length; i++) ...[
            _AchievementItem(
              item: items[i],
              iconSize: iconSize,
              width: itemWidth,
              onTap: onTap,
            ),
            if (i != items.length - 1) SizedBox(width: spacing),
          ],
        ],
      ),
    );
  }
}

class _AchievementItem extends StatelessWidget {
  final ItemHorizontalModel item;
  final double iconSize;
  final double width;
  final Function(ItemHorizontalModel)? onTap;

  const _AchievementItem({
    required this.item,
    required this.iconSize,
    required this.width,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap != null ? () => onTap!(item) : null,
        borderRadius: BorderRadius.circular(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: iconSize,
              height: iconSize,
              child: CachedImageWidget(
                path: item.imageUrl,
                fit: BoxFit.contain,
                svgScale: 1,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              item.name,
              textAlign: TextAlign.center,
              softWrap: true,
              style: AppTextStyles.bodyMedium(),
            ),
          ],
        ),
      ),
    );
  }
}
