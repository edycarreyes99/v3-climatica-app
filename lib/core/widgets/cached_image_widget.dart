import 'dart:io';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shimmer/shimmer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:v3_climatica_app/core/utils/repair_svg_util.dart';

class CachedImageWidget extends StatefulWidget {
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

  @override
  State<CachedImageWidget> createState() => _CachedImageWidgetState();
}

class _CachedImageWidgetState extends State<CachedImageWidget> {
  late final Future<File?> _svgFuture;

  bool get isSvg => widget.path.toLowerCase().endsWith(".svg");
  bool get isUrl => widget.path.startsWith("http");
  bool get isAsset => widget.path.startsWith("assets/");
  bool get isFile => File(widget.path).existsSync();

  @override
  void initState() {
    super.initState();
    if (isSvg && isUrl) {
      _svgFuture = _createFixedSvg(widget.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shimmer = SizedBox(
      width: widget.width,
      height: widget.height,
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(color: Colors.grey.shade300),
      ),
    );

    Widget image;

    if (isSvg && isUrl) {
      image = FutureBuilder<File?>(
        future: _svgFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return shimmer;
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return _errorWidget();
          }
          return Transform.scale(
            scale: widget.svgScale,
            child: SvgPicture.file(
              snapshot.data!,
              width: widget.width,
              height: widget.height,
              fit: BoxFit.contain,
            ),
          );
        },
      );
    } else if (isUrl) {
      image = FutureBuilder<File?>(
        future: _cacheImage(widget.path),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return shimmer;
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return _errorWidget();
          }

          return Image.file(
            snapshot.data!,
            width: widget.width,
            height: widget.height,
            fit: widget.fit,
          );
        },
      );
    } else if (isSvg && isAsset) {
      image = Transform.scale(
        scale: widget.svgScale,
        child: SvgPicture.asset(
          widget.path,
          width: widget.width,
          height: widget.height,
          fit: BoxFit.contain,
          placeholderBuilder: (_) => shimmer,
        ),
      );
    } else if (isFile) {
      image = Image.file(
        File(widget.path),
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
      );
    } else if (isAsset) {
      image = Image.asset(
        widget.path,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
      );
    } else {
      image = _errorWidget();
    }

    if (widget.borderRadius != null) {
      return ClipRRect(borderRadius: widget.borderRadius!, child: image);
    }

    return image;
  }

  Future<File?> _cacheImage(String url) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${dir.path}/img_cache');

      if (!imagesDir.existsSync()) {
        imagesDir.createSync(recursive: true);
      }

      final fileName = '${base64Url.encode(utf8.encode(url))}.img';
      final file = File('${imagesDir.path}/$fileName');

      // Si ya existe y tiene data, úsalo
      if (file.existsSync() && file.lengthSync() > 20) {
        return file;
      }

      final httpClient = HttpClient()
        ..connectionTimeout = const Duration(seconds: 5);

      final req = await httpClient.getUrl(Uri.parse(url));
      final res = await req.close();

      if (res.statusCode != 200) return null;

      final bytes = await consolidateHttpClientResponseBytes(res);

      if (bytes.isEmpty) return null;

      await file.writeAsBytes(bytes);

      return file;
    } catch (_) {
      return null;
    }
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

      if (file.existsSync() && file.lengthSync() > 10) {
        return file;
      }

      final httpClient = HttpClient()
        ..connectionTimeout = const Duration(seconds: 5);

      final req = await httpClient.getUrl(Uri.parse(url));
      final res = await req.close();

      if (res.statusCode != 200) return null;

      final svgString = await res.transform(utf8.decoder).join();
      if (svgString.trim().isEmpty) return null;

      final fixedSvg = repairSvgString(svgString);

      await file.writeAsString(fixedSvg);
      return file;
    } catch (_) {
      return null;
    }
  }

  Widget _errorWidget() {
    return Container(
      width: widget.width,
      height: widget.height,
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: const Icon(Icons.broken_image, color: Colors.grey, size: 28),
    );
  }
}
