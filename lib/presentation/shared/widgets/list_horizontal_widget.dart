import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';

class ListHorizontalWidget extends StatelessWidget {
  final List<ItemHorizontalModel> items;
  final double itemSize;
  final Function(ItemHorizontalModel)? onTap;

  const ListHorizontalWidget({
    super.key,
    required this.items,
    this.itemSize = 65,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: itemSize + 45,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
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
                const SizedBox(height: 6),
                SizedBox(
                  width: itemSize + 15,
                  child: Text(
                    item.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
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
