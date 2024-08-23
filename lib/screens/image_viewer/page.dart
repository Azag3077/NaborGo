import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:photo_view/photo_view.dart';

import '../../components/place_holders.dart';
import '../../components/video_player/ui.dart';
import '../../components/video_thumbnail.dart';
import '../../core/extensions/string.dart';
import 'provider.dart';

class ImageViewerPageArgs {
  ImageViewerPageArgs({
    this.title,
    required this.heroTag,
    required this.images,
    this.initialPageIndex = 0,
  });

  final String? title;
  final List<String> images;
  final String heroTag;
  final int initialPageIndex;
}

Object? getPageArgs(context) => ModalRoute.of(context)!.settings.arguments;

class ImageViewerPage extends ConsumerWidget {
  const ImageViewerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = getPageArgs(context) as ImageViewerPageArgs;
    final index = args.initialPageIndex;
    final state = ref.watch(imageViewerPageNotifierProviderAz(index));
    final notifier =
        ref.read(imageViewerPageNotifierProviderAz(index).notifier);

    return Scaffold(
      // appBar: AppBar(
      //   backgroundColor: Colors.black,
      //   foregroundColor: Colors.white,
      //   title: args.title == null
      //       ? null
      //       : Text(
      //           args.title!,
      //           maxLines: 2,
      //         ),
      // ),
      backgroundColor: Colors.black,
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          PageView.builder(
            itemCount: args.images.length,
            controller: notifier.pageController,
            onPageChanged: notifier.onPageChange,
            itemBuilder: (BuildContext context, int index) {
              final image = args.images.elementAt(index);
              // return Hero(
              return Container(
                // tag: args.heroTag,
                child: false
                    ? PhotoView(
                        minScale: PhotoViewComputedScale.contained,
                        maxScale: PhotoViewComputedScale.contained * 5,
                        imageProvider: image.isUrl
                            ? CachedNetworkImageProvider(image)
                            : Image.file(File(image)).image,
                        // : Image.asset(image).image,
                      )
                    : VideoPlayer(image),
              );
            },
          ),

          /// THE APP BAR
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              height: 100,
              child: AppBar(
                centerTitle: false,
                title: const Text(
                  'Video Player',
                  style: TextStyle(color: Colors.white),
                ),
                backgroundColor: Colors.black38,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          if (args.images.length > 17777)
            Container(
              height: 72.0,
              padding: const EdgeInsets.all(10.0),
              child: ListView.separated(
                itemCount: args.images.length,
                shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                separatorBuilder: (_, __) => const SizedBox(width: 8.0),
                itemBuilder: (BuildContext context, int index) {
                  final image = args.images.elementAt(index);

                  return MaterialButton(
                    onPressed: () => notifier.animateToPage(index),
                    minWidth: 0.0,
                    padding: EdgeInsets.zero,
                    child: Stack(
                      alignment: Alignment.topRight,
                      children: <Widget>[
                        if (image.isImageFile)
                          ImageLoader(
                            image,
                            width: 56.0,
                            fit: BoxFit.cover,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                          )
                        else
                          SizedBox(
                            width: 56.0,
                            child: VideoThumbnailWidget(
                              image,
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
        ],
      ),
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
