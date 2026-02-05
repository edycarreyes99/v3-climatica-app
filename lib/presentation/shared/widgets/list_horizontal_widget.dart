import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class ListHorizontalWidget extends StatelessWidget {
  final List<ItemHorizontalModel> items;
  final double itemSize;
  final Function(ItemHorizontalModel)? onTap;
  final double padding;

  const ListHorizontalWidget({
    super.key,
    required this.items,
    this.itemSize = 65,
    this.onTap,
    this.padding = 16,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: itemSize + 45,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: padding),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, index) {
          final item = items[index];

          return GestureDetector(
            onTap: onTap != null ? () => onTap!(item) : null,
            child: Column(
              children: [
                Container(
                  width: itemSize,
                  height: itemSize,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.cardColor),
                  clipBehavior: Clip.hardEdge,
                  child: CachedImageWidget(path: item.imageUrl, fit: BoxFit.cover, svgScale: 0.75),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: itemSize + 15,
                  child: Text(
                    item.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
