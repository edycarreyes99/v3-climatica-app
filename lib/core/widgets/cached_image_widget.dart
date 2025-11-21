import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

class CachedImageWidget extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final double svgScale;

  const CachedImageWidget({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.svgScale = 1,
  });

  bool get isSvg => path.toLowerCase().endsWith(".svg");
  bool get isUrl => path.startsWith("http");
  bool get isAsset => path.startsWith("assets/");
  bool get isFile => File(path).existsSync();

  @override
  Widget build(BuildContext context) {
    final shimmer = Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        width: width,
        height: height,
        color: Colors.grey.shade300,
      ),
    );

    Widget image;
    if (isSvg && isUrl) {
      image = Transform.scale(
        scale: 0.55,  
        child: SvgPicture.network(
          path,
          width: width,
          height: height,
          fit: BoxFit.contain,
          placeholderBuilder: (_) => shimmer,
        ),
      );
    }
    else if (isUrl) {
      image = CachedNetworkImage(
        imageUrl: path,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, __) => shimmer,
        errorWidget: (_, __, ___) => _errorWidget(),
      );
    }
    else if (isSvg && isAsset) {
      image = Transform.scale(
        scale: svgScale,
        child: SvgPicture.asset(
          path,
          width: width,
          height: height,
          fit: BoxFit.contain,
        ),
      );
    }
    else if (isFile) {
      image = Image.file(
        File(path),
        width: width,
        height: height,
        fit: fit,
      );
    }
    else if (isAsset) {
      image = Image.asset(
        path,
        width: width,
        height: height,
        fit: fit,
      );
    }
    else {
      image = _errorWidget();
    }
    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: image,
      );
    }

    return image;
  }

  Widget _errorWidget() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: const Icon(Icons.broken_image, color: Colors.grey, size: 28),
    );
  }

  
}
