import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shimmer/shimmer.dart';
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
  Future<File?>? _svgFuture;
  Future<File?>? _imgFuture;

  bool get isSvg => widget.path.toLowerCase().endsWith(".svg");
  bool get isUrl => widget.path.startsWith("http");
  bool get isAsset => widget.path.startsWith("assets/");
  bool get isFile => File(widget.path).existsSync();

  @override
  void initState() {
    super.initState();
    _primeFutures();
  }

  @override
  void didUpdateWidget(covariant CachedImageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.path != widget.path) {
      _primeFutures();
    }
  }

  void _primeFutures() {
    _svgFuture = null;
    _imgFuture = null;

    if (isUrl && isSvg) {
      _svgFuture = _createFixedSvg(widget.path);
    } else if (isUrl) {
      _imgFuture = _cacheImage(widget.path);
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
      final future = _svgFuture; // debe existir si isSvg && isUrl
      image = FutureBuilder<File?>(
        future: future,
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
      final future = _imgFuture; // debe existir si isUrl
      image = FutureBuilder<File?>(
        future: future,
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
            gaplessPlayback: true, // ✅ reduce “flash” al repintar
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
        gaplessPlayback: true,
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
    HttpClient? httpClient;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${dir.path}/img_cache');

      if (!imagesDir.existsSync()) {
        imagesDir.createSync(recursive: true);
      }

      final fileName = '${base64Url.encode(utf8.encode(url))}.img';
      final file = File('${imagesDir.path}/$fileName');

      // ✅ Si ya existe, devolvemos sin volver a “descargar”
      if (file.existsSync() && file.lengthSync() > 20) {
        return file;
      }

      httpClient = HttpClient()..connectionTimeout = const Duration(seconds: 5);

      final req = await httpClient.getUrl(Uri.parse(url));
      final res = await req.close();

      if (res.statusCode != 200) return null;

      final bytes = await consolidateHttpClientResponseBytes(res);
      if (bytes.isEmpty) return null;

      await file.writeAsBytes(bytes, flush: true);
      return file;
    } catch (_) {
      return null;
    } finally {
      httpClient?.close(force: true);
    }
  }

  Future<File?> _createFixedSvg(String url) async {
    HttpClient? httpClient;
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

      httpClient = HttpClient()..connectionTimeout = const Duration(seconds: 5);

      final req = await httpClient.getUrl(Uri.parse(url));
      final res = await req.close();

      if (res.statusCode != 200) return null;

      final svgString = await res.transform(utf8.decoder).join();
      if (svgString.trim().isEmpty) return null;

      final fixedSvg = repairSvgString(svgString);
      await file.writeAsString(fixedSvg, flush: true);
      return file;
    } catch (_) {
      return null;
    } finally {
      httpClient?.close(force: true);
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
