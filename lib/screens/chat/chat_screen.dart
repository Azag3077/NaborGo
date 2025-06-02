import 'dart:io';
import 'dart:ui';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/cupertino.dart' hide Gradient;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Gradient;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../components/video_thumbnail.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../core/extensions/duration.dart';
import '../../core/extensions/string.dart';
import 'components/message_box.dart';
import 'components/profile_image.dart';
import 'provider.dart';

class ChatScreenArgs {
  const ChatScreenArgs({
    required this.orderId,
    required this.photoFileUri,
    required this.username,
    required this.isVendorOrder,
    this.isDispute = false,
  });

  final String orderId;
  final String? photoFileUri;
  final String username;
  final bool isVendorOrder;
  final bool isDispute;
}

class ChatScreen extends ConsumerWidget {
  const ChatScreen(this.args, {super.key});

  final ChatScreenArgs args;

  static const routeName = 'chat';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photoFileUri = args.photoFileUri;
    final username = args.username;

    final state = ref.watch(chatNotifierProvider(args));
    final notifier = ref.read(chatNotifierProvider(args).notifier);

    const dimension = 64.0;
    const margin = 8.0;
    const boxHeight = dimension + (margin * 2);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        toolbarHeight: 56.0.h,
        title: Row(
          children: <Widget>[
            ProfileImage(
              imageUrl: photoFileUri,
              isActive: true,
              onTap: () => notifier.onTapProfileImage(context),
            ),
            SizedBox(width: 8.0.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(username),
                SizedBox(height: 4.0.w),
                Text(
                  'Active now',
                  style: Work4MeTextStyle.caption2Regular,
                ),
              ],
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            onPressed: notifier.onCall,
            icon: SvgPicture.asset(Work4MeSvgAssets.callOutline),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // THE CHAT BOX
            Expanded(
              child: AnimatedList(
                key: notifier.listKey,
                initialItemCount: notifier.list.length,
                padding: EdgeInsets.all(16.0.sp),
                reverse: true,
                itemBuilder: (
                  BuildContext context,
                  int index,
                  Animation<double> animation,
                ) {
                  return ChatBox(
                    currentUserId: notifier.senderUserId,
                    animation: animation,
                    item: notifier.list[index],
                    nextItem: index > 0 ? notifier.list[index - 1] : null,
                    onTap: () {},
                  );
                },
              ),
            ),

            // THE BOTTOM LAYOUT. CONSISTS OF 2 LAYOUT;
            // 1. Media/Attachment Scrollable Row
            // 2. Major Interactive Row, Which contains;
            // 2.1. Attachment Button
            // 2.2. Text Field
            // 2.3. Media Button and
            // 2.4. Send/Audio Record Button.
            DecoratedBox(
              decoration: BoxDecoration(
                color: whiteText,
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
                      height: state.medias.isEmpty ? 0 : boxHeight.h,
                      child: ListView.builder(
                        itemCount: state.medias.length,
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                        itemBuilder: (BuildContext context, int index) {
                          final media = state.medias.elementAt(index);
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
                                      borderRadius:
                                          BorderRadius.circular(12.0.r),
                                      border: Border.all(
                                        color: epicBlue.withAlpha(150),
                                        width: 1.5.w,
                                      ),
                                    ),
                                    padding: EdgeInsets.all(1.5.r),
                                    child: Container(
                                      clipBehavior: Clip.hardEdge,
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(10.5.r),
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
                                  onPressed: () => notifier.removeMedia(index),
                                  style: IconButton.styleFrom(
                                    backgroundColor: epicBlue.withAlpha(180),
                                    foregroundColor: whiteText,
                                    padding: EdgeInsets.all(4.0.sp),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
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
                      child: state.recorderState != RecorderState.recording &&
                              state.recorderState != RecorderState.paused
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
                                          onPressed: () =>
                                              notifier.onEmoji(context),
                                          style: IconButton.styleFrom(
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                          ),
                                          icon: Icon(
                                            Icons.emoji_emotions,
                                            color: textFieldBorderColor,
                                          ),
                                        ),
                                        Expanded(
                                          child: TextField(
                                            focusNode: notifier.focusNode,
                                            controller:
                                                notifier.messageController,
                                            cursorColor:
                                                epicBlue.withValues(alpha: .5),
                                            maxLines: 5,
                                            minLines: 1,
                                            onTap: notifier.onTapTextField,
                                            textCapitalization:
                                                TextCapitalization.sentences,
                                            decoration: InputDecoration(
                                              hintText: 'Send a message',
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                vertical: 10.0.h,
                                              ),
                                              isCollapsed: true,
                                              border: InputBorder.none,
                                            ),
                                          ),
                                        ),
                                        if (state.message.isEmpty &&
                                            state.medias.isEmpty)
                                          IconButton(
                                            onPressed: notifier.onAttachment,
                                            style: IconButton.styleFrom(
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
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
                                  onPressed: notifier.onMedia,
                                  icon: const Icon(
                                    Icons.add_photo_alternate_outlined,
                                    color: Colors.black54,
                                  ),
                                ),
                                IconButton(
                                  onPressed: notifier.onSend,
                                  style: IconButton.styleFrom(
                                    backgroundColor: epicBlue,
                                    foregroundColor: whiteText,
                                  ),
                                  icon: Icon(
                                    notifier.canSend
                                        ? Icons.send
                                        : Icons.mic_none_outlined,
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
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 6.0.w),
                                    child: Row(
                                      children: <Widget>[
                                        Text(state.elapsedDuration?.toStr() ??
                                            '__:__'),
                                        SizedBox(width: 8.0.w),
                                        Expanded(
                                          child: AudioWaveforms(
                                            size: Size.fromHeight(48.0.h),
                                            recorderController:
                                                notifier.audioController,
                                            waveStyle: WaveStyle(
                                              waveColor: Colors.red,
                                              extendWaveform: true,
                                              showMiddleLine: false,
                                              gradient: Gradient.linear(
                                                const Offset(70, 50),
                                                Offset(
                                                    MediaQuery.of(context)
                                                            .size
                                                            .width /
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
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      IconButton(
                                        onPressed: notifier.deleteRecording,
                                        icon: const Icon(
                                          CupertinoIcons.delete,
                                          color: Colors.blueGrey,
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: notifier.pauseOrResumeRecord,
                                        icon: Icon(state.recorderState ==
                                                RecorderState.recording
                                            ? Icons.pause
                                            : Icons.play_arrow),
                                        color: Colors.blueGrey,
                                        iconSize: 32.0.sp,
                                      ),
                                      IconButton(
                                        onPressed: notifier.onSend,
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
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              child: EmojiPicker(
                textEditingController: notifier.messageController,
                scrollController: notifier.scrollController,
                config: Config(
                  height: state.emojiShowing &&
                          !(MediaQuery.of(context).viewInsets.bottom < 0)
                      ? 280.0.h
                      : 0,
                  emojiViewConfig: EmojiViewConfig(
                    columns: 8,
                    // Issue: https://github.com/flutter/flutter/issues/28894
                    emojiSizeMax: 28 *
                        (defaultTargetPlatform == TargetPlatform.iOS
                            ? 1.2
                            : 1.0),
                  ),
                  // skinToneConfig: const SkinToneConfig(),
                  categoryViewConfig: const CategoryViewConfig(),
                  bottomActionBarConfig: const BottomActionBarConfig(
                    enabled: false,
                  ),
                  searchViewConfig: const SearchViewConfig(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
