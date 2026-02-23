import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class ListHorizontalWidget extends StatelessWidget {
  final List<ItemHorizontalModel> items;

  final double itemSize;

  final int rows;

  final double padding;
  final double spacing; 
  final double runSpacing;

  final Function(ItemHorizontalModel)? onTap;
  final int? selectedId;
  final Color? selectedColor;

  const ListHorizontalWidget({
    super.key,
    required this.items,
    this.itemSize = AppDimens.iconCircleHeight,
    this.rows = 1,
    this.padding = 16,
    this.spacing = 10,
    this.runSpacing = 14,
    this.onTap,
    this.selectedId,
    this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    final double cellWidth = itemSize + 22;

    final double cellHeight = itemSize + 28;

    final double totalHeight = (rows * cellHeight) + ((rows - 1) * runSpacing);

    return SizedBox(
      height: totalHeight,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: padding),
        child: SizedBox(
          height: totalHeight,
          child: Wrap(
            direction: Axis.vertical,
            spacing: runSpacing,
            runSpacing: spacing,
            children: List.generate(items.length, (index) {
              final item = items[index];

              return SizedBox(
                width: cellWidth,
                height: cellHeight,
                child: GestureDetector(
                  onTap: onTap != null ? () => onTap!(item) : null,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: itemSize,
                        height: itemSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.cardColor,
                          border: item.id == selectedId && selectedColor != null
                              ? Border.all(color: selectedColor!, width: 2)
                              : null,
                        ),
                        clipBehavior: Clip.hardEdge,
                        child: CachedImageWidget(
                          path: item.imageUrl,
                          fit: BoxFit.cover,
                          svgScale: 0.75,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      SizedBox(
                        width: cellWidth,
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
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
