import 'package:flutter/material.dart' hide Gradient;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../constants/asset_path.dart';
import '../../constants/text_style_constants.dart';
import 'components/emoji_picker_layout.dart';
import 'components/media_layout.dart';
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
                SizedBox(height: 4.0.h),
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
            MediaLayout(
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
              onPop: notifier.onEmoji,
            ),
          ],
        ),
      ),
    );
  }
}
