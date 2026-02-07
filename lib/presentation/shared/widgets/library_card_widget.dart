import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class LibraryCardWidget extends StatelessWidget {
  final String title;
  final Widget description;
  final String? imageUrl;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final VoidCallback? onTap;
  final String? footer;

  const LibraryCardWidget({
    super.key,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.isFavorite,
    required this.onFavoriteToggle,
    this.onTap,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Card.filled(
      color: AppColors.cardColor,
      clipBehavior: Clip.antiAlias,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: footer != null && footer!.isNotEmpty ? 4 : 3,
              child: imageUrl != null && imageUrl!.isNotEmpty
                  ? CachedImageWidget(path: imageUrl!, fit: BoxFit.cover)
                  : Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.image_not_supported, color: Colors.grey),
                    ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: AppTextStyles.bodyMediumBold(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        const SizedBox(width: AppSpacing.xs),

                        SizedBox(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(50),
                              onTap: onFavoriteToggle,
                              child: Icon(
                                isFavorite ? Icons.favorite : Icons.favorite_border,
                                color: AppColors.primary,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Flexible(
                      child: DefaultTextStyle(
                        style: AppTextStyles.bodyMedium(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        child: description,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (footer != null && footer!.isNotEmpty) ...[
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                  child: Text(footer!, style: AppTextStyles.bodySmall()),
                ),
              ),
              SizedBox(height: 8,)
            ],
          ],
        ),
      ),
    );
  }
}
