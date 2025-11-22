import 'package:flutter/material.dart' hide Gradient;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../data/models/message.dart';
import 'chat_screen_args.dart';
import 'components/chat_input_field.dart';
import 'components/emoji_picker_layout.dart';
import 'components/loading.dart';
import 'components/message_box.dart';
import 'components/profile_image.dart';
import 'provider.dart';

class ChatScreen extends ConsumerWidget {
  const ChatScreen(this.args, {super.key});

  final ChatScreenArgs args;

  static const routeName = 'chat';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chatNotifierProvider(args));
    final notifier = ref.read(chatNotifierProvider(args).notifier);

    final photoFileUri = state.photoFileUri;
    final username = state.username;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        toolbarHeight: 56.0.h,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [epicBlue, const Color(0xFF0B5AB8)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          children: <Widget>[
            Hero(
              tag: photoFileUri ?? 'photoFileUri',
              child: ProfileImage(
                imageUrl: photoFileUri,
                isActive: true,
                onTap: () => notifier.onTapProfileImage(context),
              ),
            ),
            SizedBox(width: 10.0.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    username ?? '',
                    style: TextStyle(
                      fontSize: 16.spMin,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.0.h),
                  Text(
                    'Active now',
                    style: TextStyle(
                      fontSize: 12.spMin,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            onPressed: notifier.onCall,
            icon: SvgPicture.asset(
              Work4MeSvgAssets.callOutline,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
            style: IconButton.styleFrom(
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: Builder(builder: (context) {
                if (state.isLoading) return const ChatLoadingScreen();

                // THE CHAT VIEW
                return RefreshIndicator(
                  onRefresh: notifier.refreshMessages,
                  color: epicBlue,
                  backgroundColor: Colors.white,
                  child: ListView.builder(
                    controller: notifier.scrollController,
                    padding: EdgeInsets.all(16.0.sp),
                    reverse: true,
                    itemCount: state.messages.length,
                    itemBuilder: (context, index) {
                      final message = state.messages[index];
                      final nextMessage =
                          index > 0 ? state.messages[index - 1] : null;

                      return ChatBox(
                        currentUserId: notifier.senderUserId,
                        animation: const AlwaysStoppedAnimation(1),
                        // No animation
                        item: message,
                        nextItem: nextMessage,
                        onTap: () {},
                        onRetry: message.status == MessageStatus.failed
                            ? () => notifier.retryMessage(message)
                            : null,
                      );
                    },
                  ),
                );

                /*  return AnimatedList(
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
                      onRetry: notifier.list[index].status ==
                              MessageStatus.failed
                          ? () => notifier.retryMessage(notifier.list[index])
                          : null,
                    );
                  },
                );
               */
              }),
            ),
            IgnorePointer(
              ignoring: state.isLoading,
              child: Opacity(
                opacity: state.isLoading ? .5 : 1,
                child: Column(
                  children: <Widget>[
                    // THE BOTTOM LAYOUT. CONSISTS OF 2 LAYOUT;
                    // 1. Media/Attachment Scrollable Row
                    // 2. Major Interactive Row, Which contains;
                    // 2.1. Attachment Button
                    // 2.2. Text Field
                    // 2.3. Media Button and
                    // 2.4. Send/Audio Record Button.
                    ChatInputField(
                      medias: state.medias,
                      recorderState: state.recorderState,
                      removeMedia: notifier.removeMedia,
                      onPauseOrResume: notifier.pauseOrResumeRecord,
                      onEmoji: notifier.onEmoji,
                      focusNode: notifier.focusNode,
                      controller: notifier.messageController,
                      onTap: notifier.onTapTextField,
                      message: state.message,
                      onAttachment: notifier.onAttachment,
                      onMedia: notifier.onMedia,
                      onSend: notifier.onSend,
                      canSend: notifier.canSend,
                      emojiShowing: state.emojiShowing,
                      elapsedDuration: state.elapsedDuration,
                      recorderController: notifier.audioController,
                      onDeleteRecording: notifier.deleteRecording,
                    ),
                    EmojiPickerLayout(
                      textEditingController: notifier.messageController,
                      scrollController: notifier.scrollController,
                      emojiShowing: state.emojiShowing,
                      onPop: () => notifier.onEmoji(false),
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
