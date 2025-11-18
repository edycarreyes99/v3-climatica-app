import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class CachedImageWidget extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const CachedImageWidget({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  bool get isUrl => path.startsWith("http");
  bool get isAsset => path.startsWith("assets/");
  bool get isFile => File(path).existsSync();

  @override
  Widget build(BuildContext context) {
    Widget shimmer = Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        width: width,
        height: height,
        color: Colors.grey.shade300,
      ),
    );

    Widget error = Container(
      width: width,
      height: height,
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: Icon(Icons.broken_image_outlined, size: 40, color: Colors.grey),
    );

    Widget image;

    if (isUrl) {
      image = CachedNetworkImage(
        imageUrl: path,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, __) => shimmer,
        errorWidget: (_, __, ___) => error,
      );
    } else if (isAsset) {
      image = Image.asset(
        path,
        width: width,
        height: height,
        fit: fit,
      );
    } else if (isFile) {
      image = Image.file(
        File(path),
        width: width,
        height: height,
        fit: fit,
      );
    } else {
      image = error;
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: image,
      );
    }

    return image;
  }
}
