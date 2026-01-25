import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../constants/color_constants.dart';
import '../../../camera_view/page.dart';
import '../../components/page_indicator.dart';
import 'components/modal_sheet.dart';
import 'components/painter.dart';
import 'provider.dart';

class KycStep2bTakePhotoPage extends ConsumerWidget {
  const KycStep2bTakePhotoPage({super.key});

  static const routeName = 'kyc-step-2b-take-photo';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(kycStep2bTakePhotoPageProvider);

    return CameraView(
      appBar: AppBar(
        title: const KycPageTitle(
          title: 'Upload a government ID',
          currentStep: 3,
          textColor: Colors.white,
        ),
        elevation: 1,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      onCutoutRect: notifier.onCutoutRect,
      body: CustomPaint(
        painter: HolePainter(onHoleCalculated: notifier.onHoleCalculated),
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

                    const Spacer(),

                    /// The Footer Texts
                    FilledButton(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          enableDrag: false,
                          useSafeArea: true,
                          showDragHandle: true,
                          isScrollControlled: true,
                          builder: (_) => const ProblemWithScanningModal(),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0x14F3F3F3),
                        padding: EdgeInsets.only(
                          left: 8.0.w,
                          right: 8.0.w,
                          bottom: 5.0.h,
                        ),
                        minimumSize: Size.zero,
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
                              fontSize: 12.0.spMin,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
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
