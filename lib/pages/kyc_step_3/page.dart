import 'package:camera/camera.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/page_indicator.dart';
import '../../constants/color_constants.dart';
import '../../main.dart';
import 'provider.dart';

class KycStep3TakePhotoPage extends ConsumerStatefulWidget {
  const KycStep3TakePhotoPage({super.key});

  static const routeName = 'kyc-step-3-take-photo';

  @override
  ConsumerState<KycStep3TakePhotoPage> createState() =>
      _KycStep3TakePhotoPageState();
}

class _KycStep3TakePhotoPageState extends ConsumerState<KycStep3TakePhotoPage> {
  late CameraController controller;

  @override
  void initState() {
    super.initState();
    controller = CameraController(
      cameras[0],
      ResolutionPreset.max,
    );
    controller.description;
    controller.initialize().then((_) {
      if (!mounted) {
        return;
      }
      setState(() {});
    }).catchError((Object e) {
      if (e is CameraException) {
        switch (e.code) {
          case 'CameraAccessDenied':
            // Handle access errors here.
            break;
          default:
            // Handle other errors here.
            break;
        }
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(kycStep3TakePhotoPageProvider);

    if (!controller.value.isInitialized) {
      return Container();
    }

    final ar = controller.value.aspectRatio;
    final size = MediaQuery.of(context).size;
    var scale = size.aspectRatio * ar;

    if (scale < 1) scale = 1 / scale;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          spacing: 4.0.w,
          children: <Widget>[
            const Text(
              'Upload a photo ID 1/4',
              style: TextStyle(color: Colors.white),
            ),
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
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      // body: Center(
      //   child: AspectRatio(
      //     aspectRatio: controller.value.aspectRatio,
      //     child: CameraPreview(
      //       controller,
      //       child: CustomPaint(
      //         painter: HolePainter(),
      //         child: Padding(
      //           padding: EdgeInsets.symmetric(
      //             horizontal: 16.0.w,
      //             vertical: 16.0.h,
      //           ),
      //           child: Column(
      //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //             children: <Widget>[
      //               Text.rich(
      //                 style: TextStyle(
      //                   fontSize: 20.0.spMin,
      //                   fontWeight: FontWeight.w600,
      //                   height: (24 / 20).sp,
      //                   color: Colors.white,
      //                 ),
      //                 TextSpan(
      //                   text: 'Place the ',
      //                   children: <InlineSpan>[
      //                     TextSpan(
      //                       text: 'Information Page of ID',
      //                       style: TextStyle(color: epicBlue),
      //                     ),
      //                     const TextSpan(text: ' in the frame'),
      //                   ],
      //                 ),
      //               ),
      //               Container(
      //                 padding: EdgeInsets.only(
      //                   left: 8.0.w,
      //                   right: 8.0.w,
      //                   bottom: 5.0.h,
      //                 ),
      //                 decoration: const ShapeDecoration(
      //                   color: Color(0x14F3F3F3),
      //                   shape: StadiumBorder(),
      //                 ),
      //                 child: Row(
      //                   spacing: 4.0.w,
      //                   mainAxisSize: MainAxisSize.min,
      //                   children: <Widget>[
      //                     Padding(
      //                       padding: EdgeInsets.only(top: 5.0.h),
      //                       child: Icon(
      //                         size: 14.0.sp,
      //                         color: Colors.white,
      //                         CupertinoIcons.question_circle,
      //                       ),
      //                     ),
      //                     Text(
      //                       'problem with scanning？',
      //                       style: TextStyle(
      //                         height: 1,
      //                         fontSize: 14.0.spMin,
      //                         color: Colors.white,
      //                         fontWeight: FontWeight.w600,
      //                       ),
      //                     ),
      //                   ],
      //                 ),
      //               )
      //             ],
      //           ),
      //         ),
      //       ),
      //     ),
      //   ),
      // ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: controller.buildPreview(),
          ),
          CustomPaint(
            painter: HolePainter(),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 16.0.w,
                vertical: 16.0.h,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text.rich(
                    style: TextStyle(
                      fontSize: 20.0.spMin,
                      fontWeight: FontWeight.w600,
                      height: (24 / 20).sp,
                      color: Colors.white,
                    ),
                    TextSpan(
                      text: 'Place the ',
                      children: <InlineSpan>[
                        TextSpan(
                          text: 'Information Page of ID',
                          style: TextStyle(color: epicBlue),
                        ),
                        const TextSpan(text: ' in the frame'),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.only(
                      left: 8.0.w,
                      right: 8.0.w,
                      bottom: 5.0.h,
                    ),
                    decoration: const ShapeDecoration(
                      color: Color(0x14F3F3F3),
                      shape: StadiumBorder(),
                    ),
                    child: Row(
                      spacing: 4.0.w,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Padding(
                          padding: EdgeInsets.only(top: 5.0.h),
                          child: Icon(
                            size: 14.0.sp,
                            color: Colors.white,
                            CupertinoIcons.question_circle,
                          ),
                        ),
                        Text(
                          'problem with scanning？',
                          style: TextStyle(
                            height: 1,
                            fontSize: 14.0.spMin,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
      // body: Stack(
      //   // fit: StackFit.expand,
      //   children: <Widget>[
      //     // Transform.scale(
      //     //   scale: scale,
      //     //   child: Center(
      //     //     child: CameraPreview(controller),
      //     //   ),
      //     // ),
      //
      //     ///
      //     CustomPaint(
      //       painter: HolePainter(),
      //       child: Padding(
      //         padding: EdgeInsets.symmetric(
      //           horizontal: 16.0.w,
      //           vertical: 16.0.h,
      //         ),
      //         child: Column(
      //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //           children: <Widget>[
      //             Text.rich(
      //               style: TextStyle(
      //                 fontSize: 20.0.spMin,
      //                 fontWeight: FontWeight.w600,
      //                 height: (24 / 20).sp,
      //                 color: Colors.white,
      //               ),
      //               TextSpan(
      //                 text: 'Place the ',
      //                 children: <InlineSpan>[
      //                   TextSpan(
      //                     text: 'Information Page of ID',
      //                     style: TextStyle(color: epicBlue),
      //                   ),
      //                   const TextSpan(text: ' in the frame'),
      //                 ],
      //               ),
      //             ),
      //             Container(
      //               padding: EdgeInsets.only(
      //                 left: 8.0.w,
      //                 right: 8.0.w,
      //                 bottom: 5.0.h,
      //               ),
      //               decoration: const ShapeDecoration(
      //                 color: Color(0x14F3F3F3),
      //                 shape: StadiumBorder(),
      //               ),
      //               child: Row(
      //                 spacing: 4.0.w,
      //                 mainAxisSize: MainAxisSize.min,
      //                 children: <Widget>[
      //                   Padding(
      //                     padding: EdgeInsets.only(top: 5.0.h),
      //                     child: Icon(
      //                       size: 14.0.sp,
      //                       color: Colors.white,
      //                       CupertinoIcons.question_circle,
      //                     ),
      //                   ),
      //                   Text(
      //                     'problem with scanning？',
      //                     style: TextStyle(
      //                       height: 1,
      //                       fontSize: 14.0.spMin,
      //                       color: Colors.white,
      //                       fontWeight: FontWeight.w600,
      //                     ),
      //                   ),
      //                 ],
      //               ),
      //             )
      //           ],
      //         ),
      //       ),
      //     ),
      //   ],
      // ),
    );
  }
}

class HolePainter1 extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()
      ..color = Colors.black.withValues(alpha: .7)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0.w
      ..style = PaintingStyle.stroke;

    // Full screen
    final overlay = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    // Cutout with radius
    const holeSize = 200.0;
    final borderRadius = 16.0.r;
    final center = Offset(size.width / 2, size.height / 2);
    final rRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: holeSize,
        height: holeSize,
      ),
      Radius.circular(borderRadius),
    );

    // Subtract hole from overlay
    final holePath = Path()..addRRect(rRect);
    final dimmedOverlay =
        Path.combine(PathOperation.difference, overlay, holePath);

    // Draw overlay with hole
    canvas.drawPath(dimmedOverlay, overlayPaint);

    // Draw border around the transparent cutout
    canvas.drawRRect(rRect, borderPaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class HolePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()
      ..color = Colors.black.withValues(alpha: .7)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0.w
      ..style = PaintingStyle.stroke;

    final screenWidth = size.width;
    final screenHeight = size.height;

    // Card dimensions
    final horizontalPadding = 32.0;
    final cardWidth = screenWidth - (horizontalPadding * 2);
    final aspectRatio = 1.6; // width / height
    double cardHeight = cardWidth / aspectRatio;

    // Cap the card height if it's too tall
    if (cardHeight + 100 > screenHeight) {
      cardHeight = screenHeight - 100;
    }

    final center = Offset(screenWidth / 2, screenHeight / 2);
    final rrect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: cardWidth,
        height: cardHeight,
      ),
      Radius.circular(16),
    );

    final overlay = Path()
      ..addRect(Rect.fromLTWH(0, 0, screenWidth, screenHeight));
    final hole = Path()..addRRect(rrect);
    final dimmedOverlay = Path.combine(PathOperation.difference, overlay, hole);

    canvas.drawPath(dimmedOverlay, overlayPaint);
    canvas.drawRRect(rrect, borderPaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
