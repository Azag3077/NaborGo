import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/image.dart';
import '../../core/extensions/string.dart';
import '../../screens/chat/components/chat_input_field.dart';
import '../../screens/chat/components/emoji_picker_layout.dart';
import '../../screens/chat/components/loading.dart';
import '../../screens/chat/components/message_box.dart';
import 'provider.dart';

class DisputePage extends ConsumerWidget {
  const DisputePage(this.args, {super.key});

  // String is orderId, bool is isPost
  final (String, bool) args;
  static const routeName = 'dispute';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(disputePageFutureProvider(args));
    final notifier = ref.read(disputePageFutureProvider(args).notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifier.registerAnimatedListReady();
    });
    final description = state.disputeData?.description;
    final files = state.disputeData?.fileUris ?? [];

    final disputeIsNull = state.disputeData == null;
    final isPending = state.disputeData?.status.isPending ?? true;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: Builder(
                builder: (context) {
                  if (disputeIsNull) return const ChatLoadingScreen();

                  // THE CHAT VIEW
                  return RefreshIndicator(
                    onRefresh: () async =>
                        ref.invalidate(disputePageFutureProvider(args)),
                    child: Column(
                      children: <Widget>[
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.0.w,
                            vertical: 14.0.h,
                          ),
                          margin: EdgeInsets.symmetric(
                            horizontal: 16.0.w,
                            vertical: 14.0.h,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.0.r),
                            color: Colors.white,
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 1.5.w,
                            ),
                          ),
                          child: Column(
                            spacing: 4.0.h,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Text(
                                'Dispute: '
                                '${state.disputeData!.type.label.camelCaseToWords}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  height: 1.0,
                                ),
                              ),
                              if (description != null)
                                Text(
                                  description,
                                  style: TextStyle(
                                    fontSize: 15.0.spMin,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              if (files.isNotEmpty)
                                Container(
                                  width: double.infinity,
                                  clipBehavior: Clip.hardEdge,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8.0.r),
                                  ),
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      spacing: 8.0.w,
                                      children: files.map((file) {
                                        return GestureDetector(
                                          onTap: () => notifier.showImages(
                                              context, files, file),
                                          child: ImageLoader1(
                                            file,
                                            dimension: 56.0.w,
                                            radius: 8.0.r,
                                            fit: BoxFit.cover,
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (state.disputeData!.status.isPending)
                          Container(
                            margin: EdgeInsets.only(
                              left: 16.0.w,
                              right: 16.0.w,
                              bottom: 14.0.h,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.0.w,
                              vertical: 14.0.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50.withValues(alpha: .5),
                              borderRadius: BorderRadius.circular(12.0.r),
                              border: Border.all(
                                color:
                                    Colors.amber.shade100.withValues(alpha: .5),
                                width: 1.5.w,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                const Text(
                                  'Pending',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF8C5119),
                                  ),
                                ),
                                Text(
                                  'Your review is being processed and will be visible after admin approval.',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13.0.spMin,
                                  ),
                                )
                              ],
                            ),
                          )
                        else ...[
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
                                  nextItem: index > 0
                                      ? notifier.list[index - 1]
                                      : null,
                                  onTap: () {},
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            if (isPending)
              Container(
                padding: EdgeInsets.all(12.0.w),
                margin: EdgeInsets.fromLTRB(12.0.w, 0, 12.0.w, 8.0.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.0.r),
                  border: Border.all(
                    color: Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  'You will be able to send message when an admin joins '
                  'the chat. You will be notified when that happens.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.blueGrey.shade600,
                    fontSize: 12.0.spMin,
                  ),
                ),
              ),
            IgnorePointer(
              ignoring: disputeIsNull,
              child: Opacity(
                opacity: disputeIsNull ? .5 : 1,
                child: Column(
                  children: <Widget>[
                    // THE BOTTOM LAYOUT. CONSISTS OF 2 LAYOUT;
                    // 1. Media/Attachment Scrollable Row
                    // 2. Major Interactive Row, Which contains;
                    // 2.1. Attachment Button
                    // 2.2. Text Field
                    // 2.3. Media Button and
                    // 2.4. Send/Audio Record Button.

                    if (!(state.disputeData?.outcome?.isDismissed ?? true))
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.0.w,
                          vertical: 14.0.h,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.0.r),
                          color: Colors.white,
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 1.5.w,
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.check_circle,
                              color: Colors.teal,
                            ),
                            Expanded(
                              child: Column(
                                spacing: 4.0.h,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Resolved: '
                                    '${state.disputeData!.outcome!.label.replaceFirst('Resolved', '').camelCaseToWords}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      height: 1.0,
                                    ),
                                  ),
                                  Text(
                                    'The dispute was resolved in your favor. '
                                    'You are not required to make payment',
                                    style: TextStyle(
                                      fontSize: 15.0.spMin,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                    if (state.disputeData?.status.isResolved ?? false)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.0.w,
                          vertical: 14.0.h,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.0.r),
                          color: Colors.white,
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 1.5.w,
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.check_circle,
                              color: Colors.teal,
                            ),
                            Expanded(
                              child: Column(
                                spacing: 4.0.h,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Resolved: '
                                    '${state.disputeData!.outcome!.label.replaceFirst('Resolved', '').camelCaseToWords}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      height: 1.0,
                                    ),
                                  ),
                                  Text(
                                    'The dispute was resolved in your favor. '
                                    'You are not required to make payment',
                                    style: TextStyle(
                                      fontSize: 15.0.spMin,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    else ...[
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
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
