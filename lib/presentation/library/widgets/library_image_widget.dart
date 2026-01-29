import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/carousel_widget.dart';
import 'package:v3_climatica_app/presentation/library/models/library_image_model.dart';

class LibraryImageWidget extends StatelessWidget {
  final List<LibraryImageModel> items;
  final double height;
  final String actionText;
  final bool? isFavorite;
  final Function(LibraryImageModel)? onTap;
  final Function(int)? onFavoriteTap;

  const LibraryImageWidget({
    super.key,
    required this.items,
    required this.actionText,
    this.height = 220,
    this.onTap,
    this.isFavorite,
    this.onFavoriteTap,
  });

  void _openFullScreen(BuildContext context, int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _LibraryFullScreenGallery(images: items, initialIndex: index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return CarouselWidget<LibraryImageModel>(
      items: items,
      height: height,
      autoPlay: true,
      showDots: true,
      showArrows: false,
      itemBuilder: (context, item, index) {
        return _LibraryImageCard(
          item: item,
          actionText: actionText,
          onTap: onTap,
          onFullscreenTap: () => _openFullScreen(context, index),
          isFavorite: isFavorite,
          onFavoriteTap: (id) => onFavoriteTap?.call(id),
        );
      },
    );
  }
}

class _LibraryImageCard extends StatelessWidget {
  final LibraryImageModel item;
  final String actionText;
  final Function(LibraryImageModel)? onTap;
  final VoidCallback onFullscreenTap;
  final bool? isFavorite;
  final Function(int)? onFavoriteTap;

  const _LibraryImageCard({
    required this.item,
    required this.actionText,
    this.onTap,
    required this.onFullscreenTap,
    this.isFavorite,
    this.onFavoriteTap,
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
                  : Hero(
                      tag: item.imageUrl,
                      child: CachedImageWidget(path: item.imageUrl, fit: BoxFit.cover),
                    ),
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
              bottom: 0,
              right: 10,
              child: IconButton(
                iconSize: 30,
                onPressed: onFullscreenTap,
                icon: const Icon(Icons.fullscreen),
                color: Colors.white,
              ),
            ),

            Positioned(
              top: 0,
              right: 10,
              child: IconButton(
                iconSize: 40,
                onPressed: () => onFavoriteTap?.call(item.id!),
                icon: Icon(
                  isFavorite == true ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                ),
                color: Colors.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LibraryFullScreenGallery extends StatelessWidget {
  final List<LibraryImageModel> images;
  final int initialIndex;

  const _LibraryFullScreenGallery({required this.images, required this.initialIndex});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PhotoViewGallery.builder(
            scrollPhysics: const BouncingScrollPhysics(),
            builder: (BuildContext context, int index) {
              final item = images[index];
              return PhotoViewGalleryPageOptions(
                imageProvider: CachedNetworkImageProvider(item.imageUrl),
                initialScale: PhotoViewComputedScale.contained,
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 2,
                heroAttributes: PhotoViewHeroAttributes(tag: item.imageUrl),
              );
            },
            itemCount: images.length,
            loadingBuilder: (context, event) => const Center(child: CircularProgressIndicator()),
            backgroundDecoration: const BoxDecoration(color: Colors.black),
            pageController: PageController(initialPage: initialIndex),
          ),

          Positioned(
            top: 40,
            right: 0,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}
