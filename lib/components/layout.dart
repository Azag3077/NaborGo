import 'dart:io';
import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../constants/asset_path.dart';
import '../constants/color_constants.dart';
import '../constants/text_constants.dart';
import '../constants/text_style_constants.dart';
import '../utils/validators.dart';

class TermsAndConditionLayout extends StatelessWidget {
  const TermsAndConditionLayout({
    super.key,
    this.value = false,
    this.isValidated = false,
    required this.onPressed,
    required this.onHypertextTap,
  });

  final bool value;
  final bool isValidated;
  final VoidCallback onPressed;
  final VoidCallback onHypertextTap;

  void _onPressed(FormFieldState<bool> state) {
    state.didChange(!value);
    onPressed();

    if (isValidated) {
      state.validate();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<bool>(
      validator: Validator.termsAndConditions,
      initialValue: value,
      builder: (FormFieldState<bool> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            MaterialButton(
              onPressed: () => _onPressed(state),
              elevation: 0,
              highlightElevation: 0,
              padding: EdgeInsets.symmetric(vertical: 4.sp),
              color: state.hasError
                  ? Colors.red.withValues(alpha: .08)
                  : disabledBorderColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0.r),
              ),
              child: Row(
                children: <Widget>[
                  IgnorePointer(
                    child: Checkbox(
                      value: value,
                      onChanged: (_) {},
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4.0.r),
                      ),
                      activeColor: epicBlue,
                      fillColor:
                          value ? null : WidgetStateProperty.all(whiteText),
                      side: BorderSide(
                        width: 2.0.w,
                        color: borderColor,
                      ),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        text: Work4MeText.readAndAgreed,
                        style: Work4MeTextStyle.caption2Regular.copyWith(
                          height: 1.5,
                        ),
                        children: <InlineSpan>[
                          TextSpan(
                            text: Work4MeText.termsConditions,
                            recognizer: TapGestureRecognizer()
                              ..onTap = onHypertextTap,
                            style: TextStyle(
                              color: epicBlue,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (state.hasError && state.errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 8.0).dg,
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.error,
                      size: 18.sp,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    SizedBox(width: 8.0.w),
                    Expanded(
                      child: Text(
                        state.errorText!,
                        style: Work4MeTextStyle.caption2Regular.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class DocumentCardLayout extends StatelessWidget {
  const DocumentCardLayout({
    super.key,
    required this.onTap,
    this.document,
  });

  final VoidCallback onTap;
  final String? document;

  @override
  Widget build(BuildContext context) {
    return DottedBorderContainer(
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        height: 120.0.h,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            if (document != null)
              Image.file(
                File(document!),
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            Container(
              color: document == null ? null : Colors.black38,
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  SvgPicture.asset(
                    Work4MeSvgAssets.docUpload,
                    colorFilter: document == null
                        ? null
                        : ColorFilter.mode(whiteText, BlendMode.srcIn),
                  ),
                  SizedBox(height: 10.0.h),
                  Text(
                    document == null
                        ? Work4MeText.uploadDocument
                        : Work4MeText.replaceDocument,
                    style: Work4MeTextStyle.caption1Regular.copyWith(
                      color: document == null ? null : whiteText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DottedBorderPainter extends CustomPainter {
  DottedBorderPainter({
    required this.color,
    required this.radius,
    this.strokeWidth = 3.0,
    this.gap = 4.0,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );

    final path = Path()..addRRect(rrect);

    final dashWidth = strokeWidth;
    final dashSpace = gap;
    double distance = 0.0;

    for (PathMetric pathMetric in path.computeMetrics()) {
      while (distance < pathMetric.length) {
        final path = pathMetric.extractPath(distance, distance + dashWidth);

        distance += dashWidth + dashSpace;
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(DottedBorderPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.gap != gap;
}

class DottedBorderContainer extends StatelessWidget {
  const DottedBorderContainer({
    super.key,
    required this.child,
    required this.onTap,
  });

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = 12.0.r;

    return CustomPaint(
      painter: DottedBorderPainter(
        radius: radius,
        color: borderColor,
      ),
      child: Material(
        color: containerColor,
        clipBehavior: Clip.hardEdge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
        child: InkWell(
          onTap: onTap,
          child: child,
        ),
      ),
    );
  }
}
