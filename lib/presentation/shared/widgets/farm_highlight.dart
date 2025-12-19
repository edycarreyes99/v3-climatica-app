import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/carousel_widget.dart';
import 'package:v3_climatica_app/domain/models/farm_highlight_model.dart';

class FarmHighlightCarouselWidget extends StatelessWidget {
  final List<FarmHighlightModel> items;
  final double height;

  const FarmHighlightCarouselWidget({
    super.key,
    required this.items,
    this.height = 220,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return CarouselWidget<FarmHighlightModel>(
      items: items,
      height: height,
      autoPlay: true,
      showDots: true,
      itemBuilder: (context, item, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _HighlightCard(item: item),
        );
      },
    );
  }
}

class _HighlightCard extends StatelessWidget {
  final FarmHighlightModel item;

  const _HighlightCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final isPest = item.type == 1;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: item.imageUrl.isEmpty
                  ? Container(color: Colors.grey.shade200)
                  : Image.network(
                      item.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(color: Colors.grey.shade200),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  item.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Chip(
                    label: Text(isPest ? 'Pest' : 'Disease'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
