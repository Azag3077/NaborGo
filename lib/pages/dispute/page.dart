import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/color_constants.dart';
import '../../screens/chat/components/emoji_picker_layout.dart';
import '../../screens/chat/components/media_layout.dart';
import '../../screens/chat/components/message_box.dart';
import 'provider1.dart';

class DisputePage extends ConsumerWidget {
  const DisputePage(this.args, {super.key});

  final (String, bool) args;
  static const routeName = 'dispute';

  Widget _buildLoadingSpinner(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        color: epicBlue,
        strokeCap: StrokeCap.round,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(disputePageFutureProvider(args));
    // final stateAsyncValue = ref.watch(disputePageFutureProvider(args));
    final notifier = ref.read(disputePageFutureProvider(args).notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifier.registerAnimatedListReady();
    });
    final description = state.disputeData?.description;
    final files = state.disputeData?.fileUris ?? [];

    return Scaffold(
      body: state.disputeData == null
          ? Center(
              child: CircularProgressIndicator(
                color: epicBlue,
                strokeCap: StrokeCap.round,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              ),
            )
          : SafeArea(
              child: Column(
                children: <Widget>[
                  // THE CHAT BOX

                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.0.r),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: Column(
                      spacing: 4.0.h,
                      children: <Widget>[
                        Text(
                          'Dispute: ${state.disputeData!.type.label}',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (description != null) Text(description),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              'Filed by you',
                              style: TextStyle(
                                fontSize: 12.0.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '${files.length} '
                              'file${files.length > 1 ? 's' : ''}',
                              style: TextStyle(color: epicBlue),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () {
                      ref.invalidate(disputePageFutureProvider);
                    },
                    child: Text('Retry'),
                  ),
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
              // stateAsyncValue.when(
              //   loading: () => _buildLoadingSpinner(context),
              //   error: (error, stackTrace) {
              //     if (orderDetailsAsyncValue.isLoading) {
              //       return _buildLoadingSpinner(context);
              //     }
              //
              //     return Padding(
              //       padding: EdgeInsets.only(top: 120.0.h),
              //       child: FutureErrorWidget(
              //         error: error,
              //         stackTrace: stackTrace,
              //         actionCallback: () =>
              //             ref.refresh(customerRegularOrderDetailsPageProvider(orderId)),
              //       ),
              //     );
              //   },
              //   data: (state) {
              //     return Column(
              //       children: <Widget>[
              //         // THE CHAT BOX
              //         FilledButton(
              //           onPressed: () {
              //             ref.invalidate(disputePageFutureProvider);
              //           },
              //           child: Text('Retry'),
              //         ),
              //         Expanded(
              //           child: AnimatedList(
              //             key: notifier.listKey,
              //             initialItemCount: notifier.list.length,
              //             padding: EdgeInsets.all(16.0.sp),
              //             reverse: true,
              //             itemBuilder: (
              //                 BuildContext context,
              //                 int index,
              //                 Animation<double> animation,
              //                 ) {
              //               return ChatBox(
              //                 currentUserId: notifier.senderUserId,
              //                 animation: animation,
              //                 item: notifier.list[index],
              //                 nextItem: index > 0 ? notifier.list[index - 1] : null,
              //                 onTap: () {},
              //               );
              //             },
              //           ),
              //         ),
              //
              //         // THE BOTTOM LAYOUT. CONSISTS OF 2 LAYOUT;
              //         // 1. Media/Attachment Scrollable Row
              //         // 2. Major Interactive Row, Which contains;
              //         // 2.1. Attachment Button
              //         // 2.2. Text Field
              //         // 2.3. Media Button and
              //         // 2.4. Send/Audio Record Button.
              //
              //         MediaLayout(
              //           medias: state.medias,
              //           recorderState: state.recorderState,
              //           removeMedia: notifier.removeMedia,
              //           onPauseOrResume: notifier.pauseOrResumeRecord,
              //           onEmoji: notifier.onEmoji,
              //           focusNode: notifier.focusNode,
              //           controller: notifier.messageController,
              //           onTap: notifier.onTapTextField,
              //           message: state.message,
              //           onAttachment: notifier.onAttachment,
              //           onMedia: notifier.onMedia,
              //           onSend: notifier.onSend,
              //           canSend: notifier.canSend,
              //           emojiShowing: state.emojiShowing,
              //           elapsedDuration: state.elapsedDuration,
              //           recorderController: notifier.audioController,
              //           onDeleteRecording: notifier.deleteRecording,
              //         ),
              //         EmojiPickerLayout(
              //           textEditingController: notifier.messageController,
              //           scrollController: notifier.scrollController,
              //           emojiShowing: state.emojiShowing,
              //           onPop: notifier.onEmoji,
              //         ),
              //       ],
              //     );
              //   },
              // ),
            ),
    );
  }
}
