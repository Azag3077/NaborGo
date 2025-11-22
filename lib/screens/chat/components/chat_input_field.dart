import 'dart:io';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/video_thumbnail.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/duration.dart';
import '../../../core/extensions/string.dart';

/// A reusable chat input field component that handles text input, media attachments,
/// audio recording, and emoji picker.
///
/// This component is shared between regular chat and dispute chat to maintain
/// consistent UI/UX across the app.
class ChatInputField extends StatelessWidget {
  const ChatInputField({
    super.key,
    required this.medias,
    required this.recorderState,
    required this.removeMedia,
    required this.onPauseOrResume,
    required this.onEmoji,
    required this.onAttachment,
    required this.onMedia,
    required this.onSend,
    required this.onDeleteRecording,
    required this.canSend,
    required this.emojiShowing,
    required this.focusNode,
    required this.controller,
    required this.onTap,
    required this.message,
    this.elapsedDuration,
    required this.recorderController,
  });

  final List<String> medias;
  final RecorderState? recorderState;
  final ValueChanged<int> removeMedia;
  final VoidCallback onPauseOrResume;
  final VoidCallback onEmoji;
  final VoidCallback onAttachment;
  final VoidCallback onMedia;
  final VoidCallback onSend;
  final VoidCallback onDeleteRecording;
  final bool canSend;
  final bool emojiShowing;
  final FocusNode focusNode;
  final TextEditingController controller;
  final VoidCallback onTap;
  final String message;
  final Duration? elapsedDuration;
  final RecorderController recorderController;

  @override
  Widget build(BuildContext context) {
    const dimension = 64.0;
    const margin = 8.0;
    const boxHeight = dimension + (margin * 2);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: epicBlue.withValues(alpha: 0.08),
            blurRadius: 8.r,
            spreadRadius: 0,
            offset: Offset(0.0, -2.h),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.0.h, horizontal: 4.0.w),
        child: Column(
          children: <Widget>[
            // Media preview thumbnails
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              height: medias.isEmpty ? 0 : boxHeight.h,
              child: ListView.builder(
                itemCount: medias.length,
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 12.0.w),
                itemBuilder: (BuildContext context, int index) {
                  final media = medias.elementAt(index);
                  return Stack(
                    alignment: Alignment.topRight,
                    children: <Widget>[
                      Padding(
                        padding: EdgeInsets.only(
                          top: margin.h,
                          right: margin.w,
                        ),
                        child: SizedBox.square(
                          dimension: dimension.h,
                          child: Container(
                            clipBehavior: Clip.hardEdge,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14.0.r),
                              border: Border.all(
                                color: epicBlue.withValues(alpha: 0.3),
                                width: 2.w,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: epicBlue.withValues(alpha: 0.12),
                                  offset: Offset(0, 2.h),
                                  blurRadius: 6.r,
                                ),
                              ],
                            ),
                            padding: EdgeInsets.all(2.r),
                            child: Container(
                              clipBehavior: Clip.hardEdge,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: media.isImageFile
                                  ? Image.file(
                                      File(media),
                                      fit: BoxFit.cover,
                                    )
                                  : VideoThumbnailWidget(media),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.all(2.5.sp),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              offset: Offset(0, 2.h),
                              blurRadius: 4.r,
                            ),
                          ],
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                Colors.red.shade400,
                                Colors.red.shade600
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: IconButton(
                            onPressed: () => removeMedia(index),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.all(4.0.sp),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            iconSize: 16.0.sp,
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            // Input area
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: recorderState != RecorderState.recording &&
                      recorderState != RecorderState.paused
                  ? Row(
                      children: <Widget>[
                        SizedBox(width: 10.0.w),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24.r),
                              color: Colors.white,
                              border: Border.all(
                                color: epicBlue.withValues(alpha: 0.25),
                                width: 1.5.w,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: epicBlue.withValues(alpha: 0.08),
                                  offset: Offset(0, 2.h),
                                  blurRadius: 8.r,
                                ),
                              ],
                            ),
                            child: Row(
                              children: <Widget>[
                                SizedBox(width: 4.0.w),
                                IconButton(
                                  onPressed: onEmoji,
                                  style: IconButton.styleFrom(
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    padding: EdgeInsets.all(8.0.sp),
                                  ),
                                  icon: Icon(
                                    emojiShowing
                                        ? Icons.keyboard_rounded
                                        : Icons.emoji_emotions_outlined,
                                    color: epicBlue.withValues(alpha: 0.8),
                                    size: 23.sp,
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 2.0.h,
                                      horizontal: 4.0.w,
                                    ),
                                    child: TextField(
                                      focusNode: focusNode,
                                      controller: controller,
                                      cursorColor: epicBlue,
                                      cursorWidth: 2.w,
                                      cursorRadius: Radius.circular(2.r),
                                      maxLines: 5,
                                      minLines: 1,
                                      onTap: onTap,
                                      textCapitalization:
                                          TextCapitalization.sentences,
                                      style: TextStyle(
                                        fontSize: 14.5.spMin,
                                        color: Colors.black87,
                                        fontWeight: FontWeight.w400,
                                        height: 1.4,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Type a message...',
                                        hintStyle: TextStyle(
                                          color: Colors.grey.shade400,
                                          fontSize: 14.spMin,
                                          fontWeight: FontWeight.w400,
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                          vertical: 11.0.h,
                                          horizontal: 2.0.w,
                                        ),
                                        isCollapsed: true,
                                        border: InputBorder.none,
                                      ),
                                    ),
                                  ),
                                ),
                                if (message.isEmpty && medias.isEmpty)
                                  IconButton(
                                    onPressed: onAttachment,
                                    style: IconButton.styleFrom(
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      padding: EdgeInsets.all(8.0.sp),
                                    ),
                                    icon: Icon(
                                      Icons.attach_file_rounded,
                                      color: epicBlue.withValues(alpha: 0.8),
                                      size: 23.sp,
                                    ),
                                  ),
                                SizedBox(width: 4.0.w),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 6.0.w),
                        IconButton(
                          onPressed: onMedia,
                          style: IconButton.styleFrom(
                            foregroundColor: epicBlue.withValues(alpha: 0.8),
                            padding: EdgeInsets.all(10.0.sp),
                          ),
                          icon: Icon(
                            Icons.photo_camera_outlined,
                            size: 25.sp,
                          ),
                        ),
                        SizedBox(width: 2.0.w),
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [epicBlue, const Color(0xFF0B5AB8)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: epicBlue.withValues(alpha: 0.30),
                                offset: Offset(0, 2.h),
                                blurRadius: 8.r,
                              ),
                            ],
                          ),
                          child: IconButton(
                            onPressed: onSend,
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: Colors.white,
                            ),
                            icon: Icon(
                              canSend ? Icons.send_rounded : Icons.mic_rounded,
                              size: 20.sp,
                            ),
                          ),
                        ),
                        SizedBox(width: 4.0.w),
                      ],
                    )
                  : Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6.0.w),
                      child: Column(
                        children: <Widget>[
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6.0.w),
                            child: Row(
                              children: <Widget>[
                                Text(
                                  elapsedDuration?.toStr() ?? '__:__',
                                  style: TextStyle(
                                    fontSize: 14.spMin,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                SizedBox(width: 8.0.w),
                                Expanded(
                                  child: AudioWaveforms(
                                    size: Size.fromHeight(48.0.h),
                                    recorderController: recorderController,
                                    waveStyle: WaveStyle(
                                      waveColor: epicBlue,
                                      extendWaveform: true,
                                      showMiddleLine: false,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              IconButton(
                                onPressed: onDeleteRecording,
                                style: IconButton.styleFrom(
                                  foregroundColor: Colors.red.shade400,
                                ),
                                icon: Icon(
                                  CupertinoIcons.delete,
                                  size: 24.sp,
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: epicBlueSecondary,
                                ),
                                child: IconButton(
                                  onPressed: onPauseOrResume,
                                  icon: Icon(
                                    recorderState == RecorderState.recording
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                  ),
                                  color: epicBlue,
                                  iconSize: 28.0.sp,
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [epicBlue, const Color(0xFF0B5AB8)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: epicBlue.withValues(alpha: 0.30),
                                      offset: Offset(0, 2.h),
                                      blurRadius: 8.r,
                                    ),
                                  ],
                                ),
                                child: IconButton(
                                  onPressed: onSend,
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    foregroundColor: Colors.white,
                                    iconSize: 20.0.sp,
                                  ),
                                  icon: const Icon(Icons.send_rounded),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
