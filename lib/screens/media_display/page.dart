import 'dart:io';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

import '../../components/place_holders.dart';
import '../../components/video_player/ui.dart';
import '../../components/video_thumbnail.dart';
import '../../core/extensions/num_duration.dart';
import '../../core/extensions/string.dart';
import 'components/painter.dart';
import 'models/media.dart';
import 'provider.dart';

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

class MediaDisplayPage extends ConsumerWidget {
  const MediaDisplayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = getPageArgs(context) as MediaDisplayPageArgs;
    final index = args.initialPageIndex;
    final state = ref.watch(imageViewerPageNotifierProvider(index));
    final notifier = ref.read(imageViewerPageNotifierProvider(index).notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          PhotoViewGallery.builder(
            itemCount: args.medias.length,
            pageController: notifier.pageController,
            onPageChanged: notifier.onPageChange,
            scrollPhysics: const BouncingScrollPhysics(),
            backgroundDecoration: const BoxDecoration(color: Colors.black),
            builder: (context, index) {
              final media = args.medias.elementAt(index);

              if (!media.isImage) {
                return PhotoViewGalleryPageOptions.customChild(
                  child: VideoPlayer(media.path),
                );
              }
              return PhotoViewGalleryPageOptions(
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 3,
                initialScale: PhotoViewComputedScale.contained,
                onTapUp: (_, __, ___) => notifier.onImageLayoutTap(),
                imageProvider: media.isUrl
                    ? CachedNetworkImageProvider(
                        media.path,
                        cacheKey: Uri.parse(media.path).path,
                        cacheManager: CustomCacheManager(),
                      )
                    : media.isAsset
                        ? AssetImage(media.path)
                        : FileImage(File(media.path)),
              );
            },
          ),

          /// THE APP BAR
          // if (state.showAppBarAndControlLayout)
          //   Align(
          //     alignment: Alignment.topCenter,
          //     child: SizedBox(
          //       height: 80.0.h,
          //       child: AppBar(
          //         centerTitle: false,
          //         title: Text(
          //           args.medias[state.pageIndex].title,
          //           style: const TextStyle(color: Colors.white),
          //         ),
          //         backgroundColor: Colors.black38,
          //         foregroundColor: Colors.white,
          //       ),
          //     ),
          //   ),

          TweenAnimationBuilder(
            tween: Tween<double>(
              begin: 0.0,
              end: state.showAppBarAndControlLayout ? 1.0 : 0.0,
            ),
            duration: 2500.ms,
            builder: (context, double value, _) {
              return Stack(
                children: <Widget>[
                  Align(
                    alignment: Alignment.topCenter,
                    child: Opacity(
                      opacity: value,
                      child: SizedBox(
                        height: 80.0.h,
                        child: AppBar(
                          centerTitle: false,
                          title: Text(
                            args.medias[state.pageIndex].title,
                            style: const TextStyle(color: Colors.white),
                          ),
                          backgroundColor: Colors.black38,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  // if (args.medias.length > 1 &&
                  //     state.showAppBarAndControlLayout)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      height: 72.0,
                      padding: const EdgeInsets.all(10.0),
                      child: ListView.separated(
                        itemCount: args.medias.length,
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        separatorBuilder: (_, __) => const SizedBox(width: 8.0),
                        itemBuilder: (BuildContext context, int index) {
                          final media = args.medias.elementAt(index);

                          return MaterialButton(
                            onPressed: () => notifier.animateToPage(index),
                            minWidth: 0.0,
                            padding: EdgeInsets.zero,
                            child: Stack(
                              alignment: Alignment.topRight,
                              children: <Widget>[
                                if (media.isImage)
                                  ImageLoader(
                                    media.path,
                                    width: 56.0,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                    clipBehavior: Clip.hardEdge,
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                  )
                                else
                                  SizedBox(
                                    width: 56.0,
                                    child: VideoThumbnailWidget(
                                      media.path,
                                      iconSize: 14.0.sp,
                                    ),
                                  ),
                                if (index == state.pageIndex)
                                  CustomPaint(
                                    painter: CheckerPainter(
                                      color: Theme.of(context).primaryColor,
                                    ),
                                    child: const Icon(
                                      Icons.check,
                                      size: 14.0,
                                      color: Colors.white,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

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
