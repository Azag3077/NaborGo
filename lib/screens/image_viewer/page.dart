import 'dart:io' as io;
import 'dart:math';

import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/image.dart';
import '../../core/extensions/string.dart';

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

  void _switchPage(int index) => _pageController.animateToPage(index,
      duration: Durations.medium3, curve: Curves.easeIn);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: <Widget>[
        ExtendedImageSlidePage(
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
                flightShuttleBuilder: (
                  flightContext,
                  animation,
                  flightDirection,
                  fromHeroContext,
                  toHeroContext,
                ) {
                  final targetHero = flightDirection == HeroFlightDirection.push
                      ? toHeroContext.widget
                      : fromHeroContext.widget;
                  return (targetHero as Hero).child;
                },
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
                        io.File(url),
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
        ),
        if (widget.imageUrls.length > 1)
          Container(
            height: 48.0.w + (8 * 2).w,
            padding: EdgeInsets.all(8.0.w),
            child: ListView.separated(
              itemCount: widget.imageUrls.length,
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              separatorBuilder: (_, __) => 8.0.horizontalSpace,
              itemBuilder: (BuildContext context, int index) {
                final image = widget.imageUrls.elementAt(index);

                return MaterialButton(
                  onPressed: () => _switchPage(index),
                  minWidth: 0.0,
                  padding: EdgeInsets.zero,
                  child: Stack(
                    alignment: Alignment.topRight,
                    children: <Widget>[
                      ImageLoader1(
                        image,
                        radius: 8.0.r,
                        dimension: 48.0.w,
                        fit: BoxFit.cover,
                      ),
                      ValueListenableBuilder(
                        valueListenable: _currentIndexValueNotifier,
                        builder: (BuildContext context, int pageIndex, __) {
                          if (index != pageIndex) {
                            return const SizedBox.shrink();
                          }

                          return CustomPaint(
                            painter: CheckerPainter(
                              color: Theme.of(context).primaryColor,
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 14.0,
                              color: Colors.white,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class CheckerPainter extends CustomPainter {
  CheckerPainter({
    super.repaint,
    required this.color,
  });

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();

    const wid = 25.0;
    const radius = 8.0;
    path.moveTo(size.width - wid, 0.0);
    path.lineTo(size.width - radius, 0.0);
    path.quadraticBezierTo(size.width, 0.0, size.width, radius);
    path.lineTo(size.width, wid);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
