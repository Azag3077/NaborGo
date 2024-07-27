import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../models/message.dart';

class ChatBox extends StatelessWidget {
  const ChatBox({
    super.key,
    required this.currentUserId,
    required this.animation,
    required this.item,
    this.nextItem,
    this.onTap,
  });

  final String currentUserId;
  final Animation<double> animation;
  final MessageData item;
  final MessageData? nextItem;
  final VoidCallback? onTap;

  bool get _isSender => currentUserId == item.senderId;

  Alignment get _alignment =>
      _isSender ? Alignment.centerRight : Alignment.centerLeft;

  CrossAxisAlignment get _crossAxisAlignment =>
      _isSender ? CrossAxisAlignment.end : CrossAxisAlignment.start;

  BoxDecoration get _decoration {
    if (_isSender) {
      return BoxDecoration(
        color: chatBoxColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0.r),
          topRight: Radius.circular(20.0.r),
          bottomLeft: Radius.circular(20.0.r),
        ),
      );
    }
    return BoxDecoration(
      border: Border.all(
        color: chatBoxColor,
        width: 1.2.w,
      ),
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(20.0.r),
        topRight: Radius.circular(20.0.r),
        bottomRight: Radius.circular(20.0.r),
      ),
    );
  }

  bool get shouldBuildTime {
    if (nextItem == null) {
      return true;
    }
    if (_isSender && nextItem!.senderId == currentUserId) {
      return false;
    }
    return true;
  }

  Widget _buildTimeWidget() {
    final timeText = Text(
      item.sentTime.toStr('h:mm a'),
      style: Work4MeTextStyle.caption2Regular,
    );

    if (!_isSender) {
      return timeText;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (item.isRead)
          Icon(
            Icons.done_all,
            size: 16.0.sp,
            color: epicBlue,
          )
        else
          Icon(
            Icons.done,
            size: 16.0.sp,
            color: timeText.style?.color,
          ),
        SizedBox(width: 2.0.w),
        timeText,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      sizeFactor: animation,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Align(
          alignment: _alignment,
          child: Column(
            crossAxisAlignment: _crossAxisAlignment,
            children: <Widget>[
              Container(
                decoration: _decoration,
                constraints: BoxConstraints(
                  maxWidth: MediaQuery
                      .sizeOf(context)
                      .width * .65,
                ),
                margin: EdgeInsets.only(bottom: 4.0.h),
                padding: EdgeInsets.symmetric(
                  horizontal: 16.0.w,
                  vertical: 8.0.h,
                ),
                child: Text(
                  item.text,
                  style: Work4MeTextStyle.caption1Regular
                      .copyWith(color: Colors.black),
                ),
              ),
              if (shouldBuildTime) _buildTimeWidget(),
            ],
          ),
        ),
      ),
    );
  }
}
