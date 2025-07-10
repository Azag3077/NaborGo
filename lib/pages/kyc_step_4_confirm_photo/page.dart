import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
import '../../components/page_indicator.dart';
import '../../components/text.dart';
import '../../constants/color_constants.dart';
import 'provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'dart:math';

/// A reusable placeholder widget for uploading front/back ID card photos.
/// It displays a dotted border using CustomPaint and optional label text.
class IDCardPlaceholder extends StatelessWidget {
  final String label;
  final double width;
  final double height;
  final VoidCallback? onTap;

  const IDCardPlaceholder({
    super.key,
    required this.label,
    this.width = 300,
    this.height = 180,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // Optional tap handler
      child: CustomPaint(
        painter: DottedBorderPainter(),
        child: Container(
          width: width,
          height: height,
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.camera_alt_outlined, color: Colors.grey, size: 40),
              const SizedBox(height: 12),
              Text(
                label,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom painter that draws a dashed (dotted) rectangle around the container.
class DottedBorderPainter extends CustomPainter {
  final double dashWidth;
  final double dashSpace;
  final Color color;

  DottedBorderPainter({
    this.dashWidth = 6,
    this.dashSpace = 4,
    this.color = Colors.grey,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final Path path = Path();

    // Top edge
    double x = 0;
    while (x < size.width) {
      path.moveTo(x, 0);
      path.lineTo(min(x + dashWidth, size.width), 0);
      x += dashWidth + dashSpace;
    }

    // Right edge
    double y = 0;
    while (y < size.height) {
      path.moveTo(size.width, y);
      path.lineTo(size.width, min(y + dashWidth, size.height));
      y += dashWidth + dashSpace;
    }

    // Bottom edge
    x = size.width;
    while (x > 0) {
      path.moveTo(x, size.height);
      path.lineTo(max(x - dashWidth, 0), size.height);
      x -= dashWidth + dashSpace;
    }

    // Left edge
    y = size.height;
    while (y > 0) {
      path.moveTo(0, y);
      path.lineTo(0, max(y - dashWidth, 0));
      y -= dashWidth + dashSpace;
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// class DottedBorderPainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     const double dashWidth = 6;
//     const double dashSpace = 4;
//     final paint = Paint()
//       ..color = Colors.grey
//       ..strokeWidth = 1.5
//       ..style = PaintingStyle.stroke;
//
//     final path = Path();
//
//     // Top border
//     double startX = 0;
//     while (startX < size.width) {
//       path.moveTo(startX, 0);
//       path.lineTo(min(startX + dashWidth, size.width), 0);
//       startX += dashWidth + dashSpace;
//     }
//
//     // Right border
//     double startY = 0;
//     while (startY < size.height) {
//       path.moveTo(size.width, startY);
//       path.lineTo(size.width, min(startY + dashWidth, size.height));
//       startY += dashWidth + dashSpace;
//     }
//
//     // Bottom border
//     startX = size.width;
//     while (startX > 0) {
//       path.moveTo(startX, size.height);
//       path.lineTo(max(startX - dashWidth, 0), size.height);
//       startX -= dashWidth + dashSpace;
//     }
//
//     // Left border
//     startY = size.height;
//     while (startY > 0) {
//       path.moveTo(0, startY);
//       path.lineTo(0, max(startY - dashWidth, 0));
//       startY -= dashWidth + dashSpace;
//     }
//
//     canvas.drawPath(path, paint);
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }

// class IDCardPlaceholder extends StatelessWidget {
//   final String label;
//   final VoidCallback? onTap;
//
//   const IDCardPlaceholder({
//     super.key,
//     required this.label,
//     this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: double.infinity,
//         height: 180.h,
//         padding: EdgeInsets.all(12.w),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(12.r),
//           border: Border.all(
//             color: Colors.grey,
//             style: BorderStyle.solid,
//             width: 1.5,
//           ),
//           color: Colors.grey.shade100,
//         ),
//         child: Container(
//           color: Colors.grey,
//           // borderType: BorderType.RRect,
//           // radius: Radius.circular(12.r),
//           // strokeWidth: 1.5,
//           // dashPattern: const [6, 3],
//           child: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(Icons.photo_camera_outlined, size: 36.sp, color: Colors.grey),
//                 SizedBox(height: 8.h),
//                 Text(
//                   label,
//                   style: TextStyle(
//                     fontSize: 14.sp,
//                     color: Colors.grey.shade700,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

class KycStep4ConfirmYourPhotoPage extends ConsumerWidget {
  const KycStep4ConfirmYourPhotoPage(this.image, {super.key});

  final Uint8List image;

  static const routeName = 'kyc-step-4-confirm-your-photo';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(kycStep4ConfirmYourPhotoPageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          spacing: 4.0.w,
          children: <Widget>[
            const Text('Confirm your  photo ID 2/4'),
            PageIndicator(
              length: 4,
              currentIndex: 0,
              fill: true,
              height: 4.0.h,
              activeWidth: 20.0.w,
              spacing: 9.0.w,
              activeColor: epicBlue,
              inactiveColor: const Color(0xFFD3D2D4),
              inactiveBorderColor: const Color(0xFFD3D2D4),
            ),
          ],
        ),
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 18.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            24.0.verticalSpace,

            /// Illustration
            IDCardPlaceholder(
              label: "Front of ID card",
              onTap: () {
                // handle front photo
              },
            ),
            SizedBox(height: 20.h),
            IDCardPlaceholder(
              label: "Back of ID card",
              onTap: () {
                // handle back photo
              },
            ),

            ClipRRect(
              borderRadius: BorderRadius.circular(12.0.r),
              child: SizedBox.fromSize(
                size: const Size(324.0, 202.5),
                child: Image.memory(
                  image,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            24.0.verticalSpace,

            // Instructions
            Text(
              'After detected, you photo',
              style: TextStyle(
                fontSize: 16.spMin,
                fontWeight: FontWeight.w600,
              ),
            ),
            14.0.verticalSpace,

            // Bullet points
            const _BulletText('Readable, clear and not blurry'),
            const _BulletText('Well-lit, not reflective, not too dark'),
            const _BulletText('ID occupies most of the image'),

            ///
            32.0.verticalSpace,

            Text(
              'Please confirm that',
              style: TextStyle(
                fontSize: 16.spMin,
                fontWeight: FontWeight.w600,
              ),
            ),
            14.0.verticalSpace,
            const _BulletText('ID is not expired'),
            12.0.verticalSpace,

            AppButton.filled(
              text: 'Confirm',
              padding: EdgeInsets.symmetric(vertical: 14.0.h),
              mainAxisSize: MainAxisSize.max,
              onPressed: () => notifier.onConfirm(context),
            ),
            AppButton.text(
              text: 'Retake',
              padding: EdgeInsets.symmetric(vertical: 14.0.h),
              mainAxisSize: MainAxisSize.max,
              onPressed: () => notifier.onRetake(context),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}

class _BulletText extends StatelessWidget {
  const _BulletText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        spacing: 4.0.w,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('•', style: TextStyle(fontSize: 14.spMin)),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14.spMin),
            ),
          ),
        ],
      ),
    );
  }
}
