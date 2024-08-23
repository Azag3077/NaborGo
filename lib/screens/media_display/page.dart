import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:photo_view/photo_view.dart';

import '../../components/place_holders.dart';
import '../../components/video_player/ui.dart';
import '../../components/video_thumbnail.dart';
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
    final state = ref.watch(imageViewerPageNotifierProviderAz(index));
    final notifier =
        ref.read(imageViewerPageNotifierProviderAz(index).notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          PageView.builder(
            itemCount: args.medias.length,
            controller: notifier.pageController,
            onPageChanged: notifier.onPageChange,
            itemBuilder: (BuildContext context, int index) {
              final media = args.medias.elementAt(index);
              print('${state.page > .5}, ${state.page}');
              if (media.isImage) {
                return GestureDetector(
                  onTap: notifier.onImageLayoutTap,
                  child: PhotoView(
                    minScale: PhotoViewComputedScale.contained,
                    maxScale: PhotoViewComputedScale.contained * 5,
                    imageProvider: media.isUrl
                        ? CachedNetworkImageProvider(media.path)
                        : media.isAsset
                            ? Image.asset(media.path).image
                            : Image.file(File(media.path)).image,
                  ),
                );
              }
              return VideoPlayer(
                media.path,
              );
            },
          ),

          /// THE APP BAR
          if (state.showAppBarAndControlLayout)
            Align(
              alignment: Alignment.topCenter,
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

          if (args.medias.length > 17777 && state.showAppBarAndControlLayout)
            Container(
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
        ],
      ),
    );
  }
}
