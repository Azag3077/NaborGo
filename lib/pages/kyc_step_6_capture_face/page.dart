import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/page_indicator.dart';
import '../../constants/color_constants.dart';
import '../camera_view/page.dart';
import 'components/painter.dart';
import 'provider.dart';

class KycStep6TakeCaptureFacePage extends ConsumerWidget {
  const KycStep6TakeCaptureFacePage({super.key});

  static const routeName = 'kyc-step-6-capture-face';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(kycStep6TakeCaptureFacePageProvider);

    return CameraView(
      appBar: AppBar(
        title: Column(
          spacing: 4.0.w,
          children: <Widget>[
            const Text(
              'Capture face ID 3/4',
              style: TextStyle(color: Colors.white),
            ),
            PageIndicator(
              length: 4,
              currentIndex: 2,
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
      onCutoutRect: notifier.onCutoutRect,
      lensDirection: CameraLensDirection.front,
      body: CustomPaint(
        painter: OvalHolePainter(onHoleCalculated: notifier.onHoleCalculated),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 16.0.w,
            vertical: 16.0.h,
          ),
          child: OrientationBuilder(
            builder: (context, orientation) {
              if (orientation == Orientation.portrait) {
                return Column(
                  children: <Widget>[
                    /// The Header Texts
                    const Spacer(),
                    Text(
                'Center your face',
                      style: TextStyle(
                        fontSize: 24.0.spMin,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    8.0.verticalSpace,
                    Text(
                'Align your face to the center of the selfie area and then take a photo',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16.0.spMin,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                    ),

                    200.0.verticalSpace,
                  ],
                );
              } else {
                return Row(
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
                  ],
                );
              }
            },
          ),
        ),
      ),
    );
  }
}
