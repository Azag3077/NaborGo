import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/app_buttons.dart';
import '../../../../../core/extensions/animation.dart';
import '../../../../../routers/router.dart';

class ProblemWithScanningModal extends StatelessWidget {
  const ProblemWithScanningModal({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: 24.0.h,
          horizontal: 16.0.w,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'Can’t recognize ID',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 20.0.spMin,
              ),
            ),
            24.0.verticalSpace,
            Text(
              'Please make sure that the following '
              'requirements are met when recognizing the file.',
              style: TextStyle(
                color: const Color(0xFF8D8A90),
                fontSize: 14.0.spMin,
              ),
            ),
            12.0.verticalSpace,
            const _BulletText('Please place the document on a flat surface'),
            const _BulletText('Make sure the photo is focus correctly'),
            const _BulletText('Do not take photos in the dark'),
            const _BulletText('Avoid reflections and glare'),
            24.0.verticalSpace,
            AppButton.filled(
              onPressed: () => pop(context),
              padding: EdgeInsets.symmetric(
                vertical: 14.0.h,
                horizontal: 64.0.w,
              ),
              text: 'Retry',
            ).animateBaseButton(),
          ],
        ),
      ),
    );
  }
}

class _BulletText extends StatelessWidget {
  const _BulletText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 14.spMin,
      height: (14 / 18).spMin,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        spacing: 4.0.w,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('•', style: style),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}
