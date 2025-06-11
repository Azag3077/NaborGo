import 'dart:io';
import 'dart:ui';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/cupertino.dart' hide Gradient;
import 'package:flutter/material.dart' hide Gradient;
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/video_thumbnail.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/duration.dart';
import '../../../core/extensions/string.dart';

class MediaLayout extends StatelessWidget {
  const MediaLayout({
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
            color: Colors.grey.shade200,
            blurRadius: 2.5,
            spreadRadius: .5,
            offset: const Offset(0.0, -1.0),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.0.h),
        child: Column(
          children: <Widget>[
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              height: medias.isEmpty ? 0 : boxHeight.h,
              child: ListView.builder(
                itemCount: medias.length,
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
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
                              borderRadius: BorderRadius.circular(12.0.r),
                              border: Border.all(
                                color: epicBlue.withAlpha(150),
                                width: 1.5.w,
                              ),
                            ),
                            padding: EdgeInsets.all(1.5.r),
                            child: Container(
                              clipBehavior: Clip.hardEdge,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10.5.r),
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
                        padding: EdgeInsets.all(2.0.sp),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: whiteText,
                        ),
                        child: IconButton(
                          onPressed: () => removeMedia(index),
                          style: IconButton.styleFrom(
                            backgroundColor: epicBlue.withAlpha(180),
                            foregroundColor: whiteText,
                            padding: EdgeInsets.all(4.0.sp),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          iconSize: 16.0.sp,
                          icon: const Icon(Icons.close),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: recorderState != RecorderState.recording &&
                      recorderState != RecorderState.paused
                  ? Row(
                      children: <Widget>[
                        SizedBox(width: 8.0.w),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30.r),
                              border: Border.all(
                                color: textFieldBorderColor,
                                width: 1.4.w,
                              ),
                            ),
                            child: Row(
                              children: <Widget>[
                                IconButton(
                                  onPressed: onEmoji,
                                  style: IconButton.styleFrom(
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  icon: Icon(
                                    emojiShowing
                                        ? Icons.keyboard
                                        : Icons.emoji_emotions,
                                    color: Colors.grey,
                                  ),
                                ),
                                Expanded(
                                  child: TextField(
                                    focusNode: focusNode,
                                    controller: controller,
                                    cursorColor: epicBlue.withValues(alpha: .5),
                                    maxLines: 5,
                                    minLines: 1,
                                    onTap: onTap,
                                    textCapitalization:
                                        TextCapitalization.sentences,
                                    decoration: InputDecoration(
                                      hintText: 'Send a message',
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 10.0.h,
                                      ),
                                      isCollapsed: true,
                                      border: InputBorder.none,
                                    ),
                                  ),
                                ),
                                if (message.isEmpty && medias.isEmpty)
                                  IconButton(
                                    onPressed: onAttachment,
                                    style: IconButton.styleFrom(
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    icon: const Icon(
                                      Icons.attachment,
                                      color: Colors.black54,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: onMedia,
                          icon: const Icon(
                            Icons.add_photo_alternate_outlined,
                            color: Colors.black54,
                          ),
                        ),
                        IconButton(
                          onPressed: onSend,
                          style: IconButton.styleFrom(
                            backgroundColor: epicBlue,
                            foregroundColor: whiteText,
                          ),
                          icon: Icon(
                            canSend ? Icons.send : Icons.mic_none_outlined,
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
                                Text(elapsedDuration?.toStr() ?? '__:__'),
                                SizedBox(width: 8.0.w),
                                Expanded(
                                  child: AudioWaveforms(
                                    size: Size.fromHeight(48.0.h),
                                    recorderController: recorderController,
                                    waveStyle: WaveStyle(
                                      waveColor: Colors.red,
                                      extendWaveform: true,
                                      showMiddleLine: false,
                                      gradient: Gradient.linear(
                                        const Offset(70, 50),
                                        Offset(
                                            MediaQuery.of(context).size.width /
                                                2,
                                            0),
                                        [Colors.red, Colors.green],
                                      ),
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
                                icon: const Icon(
                                  CupertinoIcons.delete,
                                  color: Colors.blueGrey,
                                ),
                              ),
                              IconButton(
                                onPressed: onPauseOrResume,
                                icon: Icon(
                                    recorderState == RecorderState.recording
                                        ? Icons.pause
                                        : Icons.play_arrow),
                                color: Colors.blueGrey,
                                iconSize: 32.0.sp,
                              ),
                              IconButton(
                                onPressed: onSend,
                                style: IconButton.styleFrom(
                                  backgroundColor: epicBlue,
                                  foregroundColor: whiteText,
                                  iconSize: 20.0.sp,
                                ),
                                icon: const Icon(Icons.send),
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
