import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/carousel_widget.dart';
import 'package:v3_climatica_app/domain/models/farm_highlight_model.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class FarmHighlightCarouselWidget extends StatelessWidget {
  final List<FarmHighlightModel> items;
  final double height;
  final String actionText;
  final Function(FarmHighlightModel)? onTap; // <-- Nuevo parámetro: callback

  const FarmHighlightCarouselWidget({
    super.key,
    required this.items,
    required this.actionText,
    this.height = 220,
    this.onTap,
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
        return _HighlightCard(
          item: item, 
          actionText: actionText,
          onTap: onTap, 
        );
      },
    );
  }
}

class _HighlightCard extends StatelessWidget {
  final FarmHighlightModel item;
  final String actionText;
  final Function(FarmHighlightModel)? onTap; 

  const _HighlightCard({
    required this.item, 
    required this.actionText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: InkWell( 
        onTap: onTap != null ? () => onTap!(item) : null,
        child: Stack(
          children: [
            Positioned.fill(
              child: item.imageUrl.isEmpty
                  ? Container(color: Colors.grey.shade300)
                  : CachedImageWidget(
                      path: item.imageUrl,
                      fit: BoxFit.cover,
                    ),
            ),

            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent, 
                      Colors.black.withValues(alpha: 0.8)
                    ],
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
                    style: AppTextStyles.bodyLarge(Colors.white),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.description,
                          style: AppTextStyles.bodyLarge(Colors.white),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            actionText,
                            style: AppTextStyles.bodySmall(Colors.white),
                          ),
                          const Icon(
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
      ),
    );
  }
}