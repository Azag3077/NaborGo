import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/animated_widgets.dart';
import '../../../constants/color_constants.dart';
import '../components/title_text.dart';

class TaskDescriptionLayout extends StatelessWidget {
  const TaskDescriptionLayout({
    super.key,
    this.title,
    this.content,
    this.onEdit,
    this.isPostOrder = false,
  });

  final String? title;
  final String? content;
  final VoidCallback? onEdit;
  final bool isPostOrder;

  @override
  Widget build(BuildContext context) {
    final noContent = title == null && content == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Row(
              spacing: 8.0.w,
              children: <Widget>[
                TitleText(isPostOrder ? 'Help Details' : 'Request Details'),
                if (noContent)
                  Padding(
                    padding: EdgeInsets.only(bottom: 8.0.h),
                    child: SizedBox.square(
                      dimension: 10.0.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.6.w,
                        color: epicBlue,
                        backgroundColor: epicBlueSecondary,
                      ),
                    ),
                  ),
              ],
            ),
            if (onEdit != null)
              IconButton(
                onPressed: onEdit,
                style: IconButton.styleFrom(
                  backgroundColor: tileColor,
                  foregroundColor: epicBlue,
                  minimumSize: Size.zero,
                  iconSize: 16.0.sp,
                ),
                icon: const Icon(Icons.edit_outlined),
              )
            else
              35.0.verticalSpace,
          ],
        ),
        CustomAnimatedSwitcher(
          value: !noContent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (content != null) ...[
                Text(
                  title ?? '',
                  style: TextStyle(
                    fontSize: 14.0.spMin,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                4.0.verticalSpace,
              ],
              Text(
                content ?? title ?? '',
                style: TextStyle(
                  fontSize: 14.0.spMin,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
        8.0.verticalSpace,
        const Divider(),
      ],
    );
  }
}
