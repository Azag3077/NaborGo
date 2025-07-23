import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../components/title_text.dart';

class TaskDescriptionLayout extends StatelessWidget {
  const TaskDescriptionLayout({
    super.key,
    required this.title,
    this.content,
    this.onEdit,
  });

  final String title;
  final String? content;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            const TitleText('Description'),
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
        if (content != null) ...[
          Text(
            title,
            style: TextStyle(
              fontSize: 14.0.spMin,
              fontWeight: FontWeight.w700,
            ),
          ),
          4.0.verticalSpace,
        ],
        Text(
          content ?? title,
          style: TextStyle(
            fontSize: 14.0.spMin,
            fontWeight: FontWeight.normal,
          ),
        ),
        8.0.verticalSpace,
        const Divider(),
      ],
    );
  }
}
