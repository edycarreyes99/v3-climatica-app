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
        return _HighlightCard(item: item);
      },
    );
  }
}

class _HighlightCard extends StatelessWidget {
  final FarmHighlightModel item;

  const _HighlightCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero, 
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(0), 
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: item.imageUrl.isEmpty
                ? Container(color: Colors.grey.shade300)
                : Image.network(
                    item.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(color: Colors.grey.shade300),
                  ),
          ),

          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                  stops: const [0.6, 1.0],
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 12,
            left: 12,
            right: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.name, 
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.description, // "Podredumbre de tallo y raíz"
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Row(
                      children: const [
                        Text(
                          "Saber más",
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Positioned(
            left: 5,
            top: 0,
            bottom: 0,
            child: Icon(Icons.chevron_left, color: Colors.white, size: 30),
          ),
          const Positioned(
            right: 5,
            top: 0,
            bottom: 0,
            child: Icon(Icons.chevron_right, color: Colors.white, size: 30),
          ),
        ],
      ),
    );
  }
}
