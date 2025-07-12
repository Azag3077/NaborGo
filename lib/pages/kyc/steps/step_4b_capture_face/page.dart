import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../constants/color_constants.dart';
import '../../../camera_view/page.dart';
import '../../components/page_indicator.dart';
import 'components/painter.dart';
import 'provider.dart';

class KycStep4bTakeCaptureFacePage extends ConsumerWidget {
  const KycStep4bTakeCaptureFacePage({super.key});

  static const routeName = 'kyc-step-4b-capture-face';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(kycStep4bTakeCaptureFacePageProvider);

    return CameraView(
      appBar: AppBar(
        title: const KycPageTitle(
          title: 'Capture face ID',
          currentStep: 4,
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
