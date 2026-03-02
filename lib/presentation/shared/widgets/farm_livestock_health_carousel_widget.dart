import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/carousel_widget.dart';
import 'package:v3_climatica_app/domain/models/farm_livestock_health_model.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class FarmLivestockHealthCarouselWidget extends StatelessWidget {
  final List<FarmLivestockHealthModel> items;
  final double height;
  final String actionText;
  final Function(FarmLivestockHealthModel)? onTap;

  const FarmLivestockHealthCarouselWidget({
    super.key,
    required this.items,
    required this.actionText,
    this.height = 220,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return CarouselWidget<FarmLivestockHealthModel>(
      items: items,
      height: height,
      autoPlay: true,
      showDots: false,
      itemBuilder: (context, item, index) {
        return _FarmLivestockHealthCard(item: item, actionText: actionText, onTap: onTap);
      },
    );
  }
}

class _FarmLivestockHealthCard extends StatelessWidget {
  final FarmLivestockHealthModel item;
  final String actionText;
  final Function(FarmLivestockHealthModel)? onTap;

  const _FarmLivestockHealthCard({required this.item, required this.actionText, this.onTap});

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
                  : CachedImageWidget(path: item.imageUrl, fit: BoxFit.cover),
            ),

            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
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
                  Text(item.description, style: AppTextStyles.bodyMedium(color: Colors.white)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: AppTextStyles.bodyLargeBold(color: Colors.white),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        children: [
                          Text(actionText, style: AppTextStyles.bodyMedium(color: Colors.white)),
                          const Icon(Icons.chevron_right, color: Colors.white, size: 18),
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
