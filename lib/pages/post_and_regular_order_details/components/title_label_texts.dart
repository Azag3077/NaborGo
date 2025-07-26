import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/animated_widgets.dart';
import '../../../constants/color_constants.dart';

class TitleLabelTexts extends StatelessWidget {
  const TitleLabelTexts({
    super.key,
    required this.label,
    this.title,
  });

  final String label;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 4.0.h,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          spacing: 8.0.w,
          children: <Widget>[
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16.0.spMin,
                color: const Color(0xFF222222),
              ),
            ),
            if (title == null)
              Center(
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
        CustomAnimatedSwitcher(
          value: title != null,
          child: Text(
            title ?? '',
            style: TextStyle(
              fontWeight: FontWeight.normal,
              fontSize: 14.0.spMin,
            ),
          ),
        ),
      ],
    );
  }
}
