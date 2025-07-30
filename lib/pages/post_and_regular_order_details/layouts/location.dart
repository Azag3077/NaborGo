import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../components/title_label_texts.dart';

class TaskLocationLayout extends StatelessWidget {
  const TaskLocationLayout({
    super.key,
    this.address,
    required this.title,
    required this.onOpenMaps,
  });

  final String title;
  final String? address;
  final VoidCallback onOpenMaps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        TitleLabelTexts(
          label: title,
          title: address,
        ),
        if (address != null) ...[
          2.0.verticalSpace,
          TextButton(
            onPressed: onOpenMaps,
            style: TextButton.styleFrom(
              foregroundColor: epicBlue,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: EdgeInsets.symmetric(
                horizontal: 2.0.w,
                vertical: 2.0.h,
              ),
              minimumSize: Size.zero,
              textStyle: TextStyle(fontSize: 14.0.spMin),
            ),
            child: const Text('Open Maps'),
          ),
        ],
        const Divider(),
        8.0.verticalSpace,
      ],
    );
  }
}
