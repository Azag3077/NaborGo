import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../utils/text_fields.dart';
import '../../../utils/validators.dart';

class DocumentPage extends StatelessWidget {
  const DocumentPage({
    super.key,
    required this.isValidated,
    required this.controller,
  });
  final bool isValidated;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0).dg,
      child: Column(
        children: <Widget>[
          CustomTextFormField(
            labelText: Work4MeText.identityVerification,
            controller: controller,
            textInputAction: TextInputAction.next,
            validator: Validator.validateName,
            isValidated: isValidated,
            itemData: FormFieldItemData(
              title: 'Choose Identity Type',
              items: List.generate(5, (index) => 'Identity ${index + 1}'),
            ),
          ),
          DottedBorderContainer(
            onTap: () {},
            child: Column(
              children: <Widget>[
                SvgPicture.asset(Work4MeSvgAssets.docUpload),
                SizedBox(height: 10.0.h),
                Text(
                  Work4MeText.uploadDocument,
                  style: Work4MeTextStyle.caption1Regular,
                ),
              ],
            ),
          ),
        ],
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
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20.0).dg,
            child: child,
          ),
        ),
      ),
    );
  }
}
