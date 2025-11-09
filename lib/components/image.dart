import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:math';

import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

import '../core/extensions/string.dart';

class DownloadLimiter {
  static final DownloadLimiter _instance = DownloadLimiter._internal();
  static bool _initialized = false;

  late final int _maxConcurrentDownloads;
  int _activeDownloads = 0;
  final Queue<_DownloadTask> _queue = Queue();

  factory DownloadLimiter({int maxConcurrent = 3}) {
    if (!_initialized) {
      _instance._maxConcurrentDownloads = maxConcurrent;
      _initialized = true;
    }
    return _instance;
  }

  DownloadLimiter._internal();

  Future<void> acquire(Future<void> Function() task) async {
    if (_activeDownloads < _maxConcurrentDownloads) {
      _activeDownloads++;
      try {
        await task();
      } finally {
        _activeDownloads--;
        _processNext();
      }
    } else {
      final completer = Completer<void>();
      _queue.add(_DownloadTask(task, completer));
      await completer.future;
    }
  }

  void _processNext() {
    if (_queue.isNotEmpty && _activeDownloads < _maxConcurrentDownloads) {
      final task = _queue.removeFirst();
      _activeDownloads++;
      task.task().whenComplete(() {
        _activeDownloads--;
        task.completer.complete();
        _processNext();
      });
    }
  }
}

class _DownloadTask {
  final Future<void> Function() task;
  final Completer<void> completer;

  _DownloadTask(this.task, this.completer);
}

class ThrottledExtendedImage extends StatefulWidget {
  const ThrottledExtendedImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.onTap,
  });

  final String url;
  final BoxFit? fit;
  final double? width;
  final double? height;
  final VoidCallback? onTap;

  @override
  State<ThrottledExtendedImage> createState() => _ThrottledExtendedImageState();
}

class _ThrottledExtendedImageState extends State<ThrottledExtendedImage> {
  bool _canLoad = false;

  @override
  void initState() {
    super.initState();
    // Delay image load until download pool allows
    DownloadLimiter().acquire(() async {
      if (mounted) {
        setState(() => _canLoad = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_canLoad) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: IgnorePointer(child: _ImagePlaceHolder()),
      );
    }

    return LayoutBuilder(
      builder: (context, c) {
        final logicalWidth = c.maxWidth.isFinite ? c.maxWidth : 300;

        final pixelRatio = MediaQuery.of(context).devicePixelRatio;
        final cacheWidth = ((logicalWidth + 200) * pixelRatio).toInt();

        return ExtendedImage.network(
          widget.url,
          fit: widget.fit,
          width: widget.width,
          height: widget.height,
          cacheWidth: cacheWidth,
          cacheKey: Uri.parse(widget.url).pathSegments.last,
          loadStateChanged: (ExtendedImageState state) {
            switch (state.extendedImageLoadState) {
              case LoadState.loading:
                return IgnorePointer(child: _ImagePlaceHolder());

              case LoadState.completed:
                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: widget.onTap,
                  child: ExtendedRawImage(
                    image: state.extendedImageInfo?.image,
                    height: widget.height,
                    width: widget.width,
                    fit: widget.fit,
                  ),
                );
              case LoadState.failed:
                return ColoredBox(
                  color: Colors.grey.shade200,
                  child: InkWell(
                    onTap: () {
                      // Try reload first
                      state.reLoadImage();
                      // Also forward tap to parent (e.g., open profile)
                      if (widget.onTap != null) widget.onTap!();
                    },
                    child: Center(
                      child: FittedBox(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            spacing: 8.0,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Icon(
                                Icons.error,
                                size: 30.0,
                                color: Colors.red.shade200,
                              ),
                              const Text(
                                'Failed to load image\nClick to reload',
                                textAlign: TextAlign.center,
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
            }
          },
        );
      },
    );
  }
}

class _ImagePlaceHolder extends StatelessWidget {
  _ImagePlaceHolder({this.baseColor})
      : _baseColor = baseColor ?? Colors.grey.shade200;
  final Color? baseColor;
  final Color _baseColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Shimmer.fromColors(
          baseColor: _baseColor,
          highlightColor: Colors.grey.shade50,
          child: Container(color: Colors.white),
        ),
        FittedBox(
          child: Padding(
            padding: EdgeInsets.all(12.0.sp),
            child: Icon(
              Icons.image,
              color: Colors.grey.shade300,
            ),
          ),
        ),
      ],
    );
  }
}

class ImageLoader1 extends StatelessWidget {
  const ImageLoader1(
    this.image, {
    super.key,
    this.fit,
    this.width,
    this.height,
    this.dimension,
    this.radius = 0.0,
    this.rounded = false,
    this.onTap,
  });

  final String image;
  final BoxFit? fit;
  final double? width;
  final double? height;
  final double? dimension;
  final double radius;
  final bool rounded;
  final VoidCallback? onTap;

  double get _radius {
    if (rounded) {
      final width = _width ?? double.infinity;
      final height = _height ?? double.infinity;
      return max(width, height) / 2;
    }

    return radius;
  }

  double? get _width => dimension ?? width;

  double? get _height => dimension ?? height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(_radius),
      child: image.isUrl
          ? ThrottledExtendedImage(
              url: image,
              fit: fit,
              width: _width,
              height: _height,
              onTap: onTap,
            )
          : Uri.encodeFull(image).pathIsAsset
              ? Image.asset(
                  image,
                  fit: fit,
                  width: _width,
                  height: _height,
                )
              : Image.file(
                  File(image),
                  fit: fit,
                  width: _width,
                  height: _height,
                ),
    );
  }
}
