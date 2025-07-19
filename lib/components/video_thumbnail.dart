import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../utils/thumbnail_generator.dart';

final _thumbnailProvider = FutureProvider.family<String?, String>(
    (_, video) => generateThumbnail(video));

class VideoThumbnailWidget extends StatelessWidget {
  const VideoThumbnailWidget(
    this.media, {
    super.key,
    this.iconSize,
  });

  final String media;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (_, WidgetRef ref, __) {
        final thumbnailAsyncValue = ref.watch(_thumbnailProvider(media));

        if (thumbnailAsyncValue.isLoading) {
          return Align(
            alignment: Alignment.center,
            child: CircularProgressIndicator(
              color: epicBlue,
              backgroundColor: epicBlue.withValues(alpha: .3),
            ),
          );
        }
        if (thumbnailAsyncValue.hasValue && thumbnailAsyncValue.value != null) {
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Image.file(
                File(thumbnailAsyncValue.value!),
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
              Container(
                padding: EdgeInsets.all(8.0.sp),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white12,
                ),
                child: Icon(
                  Icons.play_arrow,
                  color: epicBlue,
                  size: iconSize,
                ),
              ),
            ],
          );
        }
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              'Error loading media file',
              textAlign: TextAlign.center,
            ),
          ),
        );
      },
    );
  }
}
