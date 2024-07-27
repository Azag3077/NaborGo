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
    final state = ref.watch(chatNotifierProvider(receiverId));
    final notifier = ref.read(chatNotifierProvider(receiverId).notifier);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        toolbarHeight: 56.0.h,
        title: Row(
          children: <Widget>[
            ProfileImage(
              imageUrl: Work4MeAssetsPath.chatProfileImg,
              isActive: true,
              onTap: notifier.onTapProfileImage,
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
          Container(
            padding: EdgeInsets.symmetric(vertical: 16.0.h),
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
            child: Row(
              children: <Widget>[
                IconButton(
                  onPressed: notifier.onAttachment,
                  icon: const Icon(
                    Icons.attachment,
                    color: Colors.black54,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: notifier.messageController,
                    cursorColor: epicBlue.withOpacity(.5),
                    maxLines: 5,
                    minLines: 1,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: 'Send a message',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8.0.h,
                      ),
                      isCollapsed: true,
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30.r),
                        borderSide: BorderSide(
                          color: epicBlue,
                          width: 1.4.w,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30.r),
                        borderSide: BorderSide(
                          color: textFieldBorderColor,
                          width: 1.4.w,
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: notifier.onPhoto,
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
                  icon: Icon(state.message.trim().isEmpty
                      ? Icons.mic_none_outlined
                      : Icons.send),
                ),
                SizedBox(width: 4.0.w),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
