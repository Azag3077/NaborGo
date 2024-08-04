import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_style_constants.dart';
import 'components/message_box.dart';
import 'components/profile_image.dart';
import 'provider.dart';

class ChatScreen extends ConsumerWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final receiverId = ModalRoute.of(context)!.settings.arguments as String;
    final state = ref.watch(chatNotifierProviderAz(receiverId));
    final notifier = ref.read(chatNotifierProviderAz(receiverId).notifier);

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
              imageUrl: Work4MeAssetsPath.chatProfileImg,
              isActive: true,
              onTap: () => notifier.onTapProfileImage(context),
            ),
            SizedBox(width: 8.0.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('Glitz Makeup Studio'),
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
      body: Column(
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
                  currentUserId: notifier.currentUserId,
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
                                      borderRadius:
                                          BorderRadius.circular(10.5.r),
                                    ),
                                    child: Image.file(
                                      File(media.path),
                                      fit: BoxFit.cover,
                                    ),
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
                  Row(
                    children: <Widget>[
                      AnimatedSize(
                        duration: const Duration(milliseconds: 400),
                        child: Container(
                          child: state.medias.isEmpty
                              ? IconButton(
                                  onPressed: notifier.onAttachment,
                                  icon: const Icon(
                                    Icons.attachment,
                                    color: Colors.black54,
                                  ),
                                )
                              : SizedBox(width: 12.0.w),
                        ),
                      ),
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
                                onPressed: () {},
                                icon: Icon(
                                  Icons.emoji_emotions,
                                  color: textFieldBorderColor,
                                ),
                              ),
                              Expanded(
                                child: TextField(
                                  controller: notifier.messageController,
                                  cursorColor: epicBlue.withOpacity(.5),
                                  maxLines: 5,
                                  minLines: 1,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  decoration: InputDecoration(
                                    hintText: 'Send a message',
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 10.0.h,
                                    ),
                                    isCollapsed: true,
                                    border: InputBorder.none,
                                    // focusedBorder: OutlineInputBorder(
                                    //   borderRadius: BorderRadius.circular(30.r),
                                    //   borderSide: BorderSide(
                                    //     color: epicBlue,
                                    //     width: 1.4.w,
                                    //   ),
                                    // ),
                                    // enabledBorder: OutlineInputBorder(
                                    //   borderRadius: BorderRadius.circular(30.r),
                                    //   borderSide: BorderSide(
                                    //     color: textFieldBorderColor,
                                    //     width: 1.4.w,
                                    //   ),
                                    // ),
                                  ),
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
                        icon: Icon(notifier.canSend
                            ? Icons.send
                            : Icons.mic_none_outlined),
                      ),
                      SizedBox(width: 4.0.w),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
