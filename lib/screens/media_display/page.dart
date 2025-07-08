import 'dart:io';
import 'dart:math';

import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';

import '../../core/extensions/string.dart';
import 'models/media.dart';

class MediaDisplayPageArgs {
  MediaDisplayPageArgs({
    required this.heroTag,
    required this.medias,
    this.initialPageIndex = 0,
  });

  final List<Media> medias;
  final String heroTag;
  final int initialPageIndex;
}

Object? getPageArgs(context) => ModalRoute.of(context)!.settings.arguments;

class PhotoPreviewPage extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;

  const PhotoPreviewPage({
    super.key,
    required this.imageUrls,
    this.initialIndex = 0,
  });

  static const routeName = 'photo-preview';

  @override
  State<PhotoPreviewPage> createState() => _PhotoPreviewPageState();
}

class _PhotoPreviewPageState extends State<PhotoPreviewPage> {
  final slidePageKey = GlobalKey<ExtendedImageSlidePageState>();

  late ExtendedPageController _pageController;
  final _currentIndexValueNotifier = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();

    _currentIndexValueNotifier.value = widget.initialIndex;
    _pageController = ExtendedPageController(initialPage: widget.initialIndex);
  }

  void _onPageChanged(int index) => _currentIndexValueNotifier.value = index;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExtendedImageSlidePage(
      key: slidePageKey,
      slideAxis: SlideAxis.vertical,
      slideType: SlideType.onlyImage,
      resetPageDuration: const Duration(milliseconds: 300),
      slidePageBackgroundHandler: (offset, size) {
        final opacity = offset.dy.abs() / (size.height / 2.0);

        final alpha = min(1.0, max(1.0 - opacity, 0.0));
        return Colors.black.withValues(alpha: alpha);
      },
      child: ExtendedImageGesturePageView.builder(
        controller: _pageController,
        itemCount: widget.imageUrls.length,
        onPageChanged: _onPageChanged,
        itemBuilder: (context, index) {
          final url = widget.imageUrls[index];
          return Hero(
            tag: url,
            child: url.isUrl
                ? ExtendedImage.network(
                    url,
                    fit: BoxFit.contain,
                    mode: ExtendedImageMode.gesture,
                    enableSlideOutPage: true,
                    cacheWidth: 1000,
                    cacheKey: Uri.parse(url).pathSegments.last,
                    initGestureConfigHandler: (_) {
                      return GestureConfig(
                        minScale: 1.0,
                        maxScale: 4.0,
                        initialScale: 1.0,
                        inPageView: true,
                      );
                    },
                  )
                : ExtendedImage.file(
                    File(url),
                    fit: BoxFit.contain,
                    mode: ExtendedImageMode.gesture,
                    enableSlideOutPage: true,
                    cacheWidth: 1000,
                    initGestureConfigHandler: (_) {
                      return GestureConfig(
                        minScale: 1.0,
                        maxScale: 4.0,
                        initialScale: 1.0,
                        inPageView: true,
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}
