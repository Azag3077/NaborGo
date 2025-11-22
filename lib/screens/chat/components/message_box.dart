import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:open_file/open_file.dart';

import '../../../components/image.dart';
import '../../../components/video_thumbnail.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../core/extensions/string.dart';
import '../../../data/models/message.dart';
import '../../../routers/app_routes.dart';
import '../../image_viewer/page.dart';
import 'audio_player.dart';

class ChatBox extends StatelessWidget {
  const ChatBox(
      {super.key,
      this.currentUserId,
      required this.animation,
      required this.item,
      this.nextItem,
      this.onTap,
      this.onRetry});

  final String? currentUserId;
  final Animation<double> animation;
  final MessageData item;
  final MessageData? nextItem;
  final VoidCallback? onTap;
  final VoidCallback? onRetry;

  bool get _isSender => currentUserId == item.senderUserId;

  Alignment get _alignment =>
      _isSender ? Alignment.centerRight : Alignment.centerLeft;

  CrossAxisAlignment get _crossAxisAlignment =>
      _isSender ? CrossAxisAlignment.end : CrossAxisAlignment.start;

  BoxDecoration get _decoration {
    if (_isSender) {
      return BoxDecoration(
        gradient: LinearGradient(
          colors: [epicBlue, const Color(0xFF0B5AB8)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0.r),
          topRight: Radius.circular(20.0.r),
          bottomLeft: Radius.circular(20.0.r),
        ),
        boxShadow: [
          BoxShadow(
            color: epicBlue.withValues(alpha: 0.20),
            offset: Offset(0, 2.h),
            blurRadius: 6.r,
          ),
        ],
      );
    }
    return BoxDecoration(
      color: Colors.white,
      border: Border.all(
        color: epicBlueSecondary,
        width: 1.5.w,
      ),
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(20.0.r),
        topRight: Radius.circular(20.0.r),
        bottomRight: Radius.circular(20.0.r),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withValues(alpha: 0.08),
          offset: Offset(0, 2.h),
          blurRadius: 4.r,
        ),
      ],
    );
  }

  Widget _buildInlineTimeWidget() {
    final localTime = item.sentTime?.toLocal();
    
    final List<Widget> children = [];

    if (_isSender) {
      // Handle based on message status
      switch (item.status) {
        case MessageStatus.pending:
          children.add(Icon(
            Icons.access_time_rounded,
            size: 12.0.sp,
            color: _isSender ? Colors.white.withValues(alpha: 0.7) : Colors.grey.shade500,
          ));
          break;
        case MessageStatus.sent:
          children.add(Icon(
            Icons.done_all_rounded,
            size: 12.0.sp,
            color: _isSender ? Colors.white.withValues(alpha: 0.7) : epicBlue.withValues(alpha: 0.7),
          ));
          break;
        case MessageStatus.failed:
          children.add(GestureDetector(
            onTap: onRetry,
            child: Icon(
              Icons.error_outline_rounded,
              size: 12.0.sp,
              color: Colors.red.shade400,
            ),
          ));
          break;
      }

      children.add(SizedBox(width: 4.0.w));
    }

    children.add(Text(
      localTime?.toStr('h:mm a') ?? '',
      style: TextStyle(
        fontSize: 10.spMin,
        color: _isSender ? Colors.white.withValues(alpha: 0.7) : Colors.grey.shade500,
        fontWeight: FontWeight.w400,
      ),
    ));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  Widget _buildMedia({required BuildContext context, required int index}) {
    final media = item.medias.elementAt(index);
    late final Widget child;

    if (media.isImageFile) {
      child = ImageLoader1(
        media,
        dimension: double.infinity,
        fit: BoxFit.cover,
      );
    } else {
      child = VideoThumbnailWidget(media);
    }

    // final
    return GestureDetector(
      onTap: () => _onMediaTap(context, index),
      child: Hero(
        tag: item.medias.elementAt(index),
        child: child,
      ),
    );
  }

  void _onMediaTap(BuildContext context, int index) {
    final page = PhotoPreviewPage(imageUrls: item.medias, initialIndex: index);
    navigateWithFade(context, page);

    FocusManager.instance.primaryFocus?.unfocus();
  }

  Widget _buildMediaWidget({
    required BuildContext context,
    required double width,
  }) {
    final gap = 2.0.h;
    final mediaLen = item.medias.length;
    final extra = mediaLen - 4;

    return Container(
      width: width - 25.w,
      height: 200.0.h,
      decoration: _decoration,
      padding: EdgeInsets.all(gap),
      child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: _decoration.copyWith(
          borderRadius: _decoration.borderRadius?.subtract(
            BorderRadius.circular(gap),
          ),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                children: <Widget>[
                  Expanded(child: _buildMedia(context: context, index: 0)),
                  if (mediaLen != 1 && mediaLen != 3) ...[
                    SizedBox(height: gap),
                    Expanded(
                      child: _buildMedia(
                          context: context, index: mediaLen == 2 ? 1 : 2),
                    ),
                  ]
                ],
              ),
            ),
            if (mediaLen > 2) ...[
              SizedBox(width: gap),
              Expanded(
                child: Column(
                  children: <Widget>[
                    Expanded(child: _buildMedia(context: context, index: 1)),
                    SizedBox(height: gap),
                    Expanded(
                      child: extra <= 0
                          ? _buildMedia(
                              context: context,
                              index: mediaLen == 3 ? 2 : 3,
                            )
                          : Stack(
                              alignment: Alignment.center,
                              children: <Widget>[
                                _buildMedia(context: context, index: 3),
                                SizedBox.square(
                                  dimension: 40.0.h,
                                  child: DecoratedBox(
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.black26,
                                    ),
                                    child: Center(
                                      child: Text(
                                        '+$extra',
                                        style: TextStyle(
                                          fontSize: 18.0.spMin,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                          shadows: const <Shadow>[
                                            BoxShadow(
                                              color: Colors.black,
                                              spreadRadius: 3,
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentsWidget({
    required BuildContext context,
    required double width,
  }) {
    return Container(
      width: width - 25.w,
      decoration: _decoration,
      padding: EdgeInsets.all(12.0.sp),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: item.attachments.length,
        separatorBuilder: (_, __) => SizedBox(height: 8.0.h),
        itemBuilder: (BuildContext context, int index) {
          final attachment = item.attachments.elementAt(index);
          final file = File(attachment);
          final fileName = attachment.split('/').last;
          final fileExtension = fileName.split('.').last.toUpperCase();
          
          String fileSize = 'Unknown';
          try {
            final sizeInBytes = file.statSync().size;
            if (sizeInBytes < 1024) {
              fileSize = '$sizeInBytes B';
            } else if (sizeInBytes < 1024 * 1024) {
              fileSize = '${(sizeInBytes / 1024).toStringAsFixed(1)} KB';
            } else {
              fileSize = '${(sizeInBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
            }
          } catch (e) {
            fileSize = 'Unknown';
          }

          return GestureDetector(
            onTap: () => OpenFile.open(attachment, linuxByProcess: true),
            child: Container(
              decoration: BoxDecoration(
                color: _isSender 
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.grey.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12.r),
              ),
              padding: EdgeInsets.all(12.0.sp),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 40.sp,
                    height: 40.sp,
                    decoration: BoxDecoration(
                      color: _isSender
                          ? Colors.white.withValues(alpha: 0.2)
                          : Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      Icons.insert_drive_file_rounded,
                      color: _isSender ? Colors.white : Colors.grey.shade700,
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 12.0.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          fileName,
                          style: TextStyle(
                            color: _isSender ? Colors.white : Colors.black87,
                            fontSize: 13.spMin,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2.h),
                        Row(
                          children: <Widget>[
                            Text(
                              fileSize,
                              style: TextStyle(
                                color: _isSender 
                                    ? Colors.white.withValues(alpha: 0.7)
                                    : Colors.grey.shade600,
                                fontSize: 11.spMin,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6.0.w),
                              child: SizedBox.square(
                                dimension: 3.0.w,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _isSender
                                        ? Colors.white.withValues(alpha: 0.5)
                                        : Colors.grey.shade500,
                                  ),
                                ),
                              ),
                            ),
                            Text(
                              fileExtension,
                              style: TextStyle(
                                color: _isSender
                                    ? Colors.white.withValues(alpha: 0.7)
                                    : Colors.grey.shade600,
                                fontSize: 11.spMin,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.download_rounded,
                    color: _isSender 
                        ? Colors.white.withValues(alpha: 0.7)
                        : Colors.grey.shade600,
                    size: 20.sp,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAudioWidget({
    required BuildContext context,
    required double width,
  }) {
    return SizedBox(
      width: width - 25.w,
      child: Container(
        width: width - 25.w,
        decoration: _decoration,
        padding: EdgeInsets.all(2.0.h),
        child: Container(
          clipBehavior: Clip.hardEdge,
          decoration: _decoration.copyWith(
            borderRadius: _decoration.borderRadius?.subtract(
              BorderRadius.circular(2.0.r),
            ),
          ),
          child: AudioPlayer(
            item.audio!,
            key: ValueKey('${item.id ?? item.sentTime?.toIso8601String() ?? ""}_${item.audio}'),
          ),
          // child: WaveBubble(item.audio!),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width * .67;

    return SizeTransition(
      key: GlobalKey(),
      sizeFactor: animation,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Align(
          alignment: _alignment,
          child: Column(
            crossAxisAlignment: _crossAxisAlignment,
            children: <Widget>[
              if (item.message != null && item.message.toString().isNotEmpty)
                Container(
                  decoration: _decoration,
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  margin: EdgeInsets.only(bottom: 4.0.h),
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0.w,
                    vertical: 10.0.h,
                  ),
                  child: Column(
                    crossAxisAlignment: _crossAxisAlignment,
                    children: [
                      Text(
                        item.message.toString(),
                        style: Work4MeTextStyle.caption1Regular.copyWith(
                          color: _isSender ? Colors.white : Colors.black87,
                          fontSize: 14.spMin,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 4.0.h),
                      _buildInlineTimeWidget(),
                    ],
                  ),
                ),
              if (item.medias.isNotEmpty)
                Column(
                  crossAxisAlignment: _crossAxisAlignment,
                  children: [
                    _buildMediaWidget(context: context, width: maxWidth),
                    SizedBox(height: 4.0.h),
                    _buildInlineTimeWidget(),
                  ],
                ),
              if (item.attachments.isNotEmpty)
                Column(
                  crossAxisAlignment: _crossAxisAlignment,
                  children: [
                    _buildAttachmentsWidget(context: context, width: maxWidth),
                    SizedBox(height: 4.0.h),
                    _buildInlineTimeWidget(),
                  ],
                ),
              if (item.audio?.isNotEmpty ?? false)
                Column(
                  crossAxisAlignment: _crossAxisAlignment,
                  children: [
                    _buildAudioWidget(context: context, width: maxWidth),
                    SizedBox(height: 4.0.h),
                    _buildInlineTimeWidget(),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
