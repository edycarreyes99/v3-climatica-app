import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:v3_climatica_app/core/utils/repair_svg_util.dart';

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
      image = FutureBuilder<File?>(
        future: _createFixedSvg(path),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return shimmer;
          final file = snapshot.data!;
          return Transform.scale(
            scale: 0.55,
            child: SvgPicture.file(
              file,
              width: width,
              height: height,
              fit: BoxFit.contain,
            ),
          );
        },
      );
    } else if (isUrl) {
      image = CachedNetworkImage(
        imageUrl: path,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, __) => shimmer,
        errorWidget: (_, __, ___) => _errorWidget(),
      );
    } else if (isSvg && isAsset) {
      image = Transform.scale(
        scale: svgScale,
        child: SvgPicture.asset(
          path,
          width: width,
          height: height,
          fit: BoxFit.contain,
        ),
      );
    } else if (isFile) {
      image = Image.file(File(path), width: width, height: height, fit: fit);
    } else if (isAsset) {
      image = Image.asset(path, width: width, height: height, fit: fit);
    }
    // ===== Error
    else {
      image = _errorWidget();
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: image);
    }

    return image;
  }

  Future<File?> _createFixedSvg(String url) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final svgsDir = Directory('${dir.path}/svg_cache');
      if (!svgsDir.existsSync()) {
        svgsDir.createSync(recursive: true);
      }
      final fileName = '${base64Url.encode(utf8.encode(url))}.svg';
      final file = File('${svgsDir.path}/$fileName');

      //Get fixed SVG from cache or download and fix it
      if (file.existsSync()) {
        return file;
      }
      final httpClient = HttpClient();
      final req = await httpClient.getUrl(Uri.parse(url));
      final res = await req.close();
      final svgString = await res.transform(utf8.decoder).join();

      // Fix SVG content
      final fixedSvg = repairSvgString(svgString);
      await file.writeAsString(fixedSvg);
      return file;
    } catch (e) {
      return null;
    }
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
