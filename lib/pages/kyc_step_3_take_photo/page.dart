import 'package:camera/camera.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/page_indicator.dart';
import '../../constants/color_constants.dart';
import '../camera_view/page.dart';
import 'components/modal_sheet.dart';
import 'components/painter.dart';
import 'provider.dart';

class KycStep3TakePhotoPage extends ConsumerStatefulWidget {
  const KycStep3TakePhotoPage({super.key});

  static const routeName = 'kyc-step-3-take-photo';

  @override
  ConsumerState<KycStep3TakePhotoPage> createState() =>
      _KycStep3TakePhotoPageState();
}

class _KycStep3TakePhotoPageState extends ConsumerState<KycStep3TakePhotoPage> {
  final GlobalKey _cutoutKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // final notifier = ref.read(kycStep3TakePhotoPageProvider1.notifier);
    // notifier.initialize().then((controller) => _controller = controller);
  }

  double invertRatio(double ratio) => 1 / ratio;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(kycStep3TakePhotoPageProvider);
    final notifier = ref.read(kycStep3TakePhotoPageProvider.notifier);

    return CameraView(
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
      cutoutRect: notifier.cutoutRect,
      body: CustomPaint(
        painter: HolePainter(
          onHoleCalculated: notifier.onHoleCalculated,
        ),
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

                    /// The control button(s)

                    8.0.verticalSpace,

                    /// The Footer Texts
                    FilledButton(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          enableDrag: false,
                          useSafeArea: true,
                          showDragHandle: true,
                          isScrollControlled: true,
                          builder: (_) =>
                          const ProblemWithScanningModal(),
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
      onCapture: (result) => notifier.onCapture(context, result),
    );

    var a = 4/3;
    var b = 9/16;
    print(['Azag:', a, b]);
    print(['Azag:', 1/(3/4), 1/(16/9)]);
    print(['Azag:', invertRatio(a), invertRatio(b)]);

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
      body: LayoutBuilder(builder: (context, snapshot) {
        print(snapshot);
        return Builder(
          builder: (BuildContext context) {
            if (!state.isInitialized) {
              return Center(
                child: CircularProgressIndicator(
                  color: epicBlue,
                  strokeCap: StrokeCap.round,
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                ),
              );
            }

            // final camAspectRatio = _controller.value.aspectRatio;
            // final size = MediaQuery.of(context).size;
            // var scale = size.aspectRatio * camAspectRatio;
            //
            // if (scale < 1) scale = 1 / scale;

            // return SizedBox.expand(
            //   child: FittedBox(
            //     fit: BoxFit.cover,
            //     child: SizedBox(
            //       // width: _controller.value.previewSize!.height,
            //       // height: _controller.value.previewSize!.width,
            //       width: 300, // or any fixed size
            //       height: 300, // same as width for 1:1
            //       child: CameraPreview(_controller),
            //     ),
            //   ),
            // );


            return Center(
              child: GestureDetector(
                onTap: () => notifier.captureAndCrop(context, _cutoutKey),
                // child: Container(
                child: AspectRatio(
                  // aspectRatio: 1.3,
                  // aspectRatio: 1 /1,
                  // aspectRatio: 1.0,
                  // aspectRatio: 1/_controller.value.aspectRatio,
                  aspectRatio: 1/MediaQuery.of(context).size.aspectRatio,
                  // child: CameraPreview(_controller),
                ),
              ),
            );

            return Stack(
              // fit: StackFit.expand,
              children: <Widget>[
                /// The Camera View
                SizedBox.fromSize(
                  size: Size(260, 210),
                  // child: Transform.scale(
                  //   scale: scale,
                  //   child: Center(child: _controller.buildPreview()),
                  // ),
                  // child: _controller.buildPreview(),
                ),

                /// The overlay
                CustomPaint(
                  painter: HolePainter(
                    onHoleCalculated: notifier.onHoleCalculated,
                  ),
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
                              // Text.rich(
                              //   style: TextStyle(
                              //     fontSize: 20.0.spMin,
                              //     fontWeight: FontWeight.w600,
                              //     height: (24 / 20).sp,
                              //     color: Colors.white,
                              //   ),
                              //   TextSpan(
                              //     text: 'Place the ',
                              //     children: <InlineSpan>[
                              //       TextSpan(
                              //         text: 'Information Page of ID',
                              //         style: TextStyle(color: epicBlue),
                              //       ),
                              //       const TextSpan(text: ' in the frame'),
                              //     ],
                              //   ),
                              // ),

                              const Spacer(),

                              /// The control button(s)
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  IconButton(
                                    onPressed: notifier.toggleFlash,
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.black26,
                                      foregroundColor: Colors.white,
                                      iconSize: 20.0.sp,
                                    ),
                                    icon: Icon(
                                      state.flashMode == FlashMode.off
                                          ? Icons.flash_on
                                          : Icons.flash_off,
                                    ),
                                  ),
                                  FloatingActionButton(
                                    onPressed: () => {},
                                        // notifier.onCapture(context),
                                    shape: const CircleBorder(),
                                    child: state.isCapturing
                                        ? CircularProgressIndicator(
                                            color: epicBlue,
                                            strokeCap: StrokeCap.round,
                                            backgroundColor: Theme.of(context)
                                                .colorScheme
                                                .primaryContainer,
                                          )
                                        : Icon(Icons.camera, size: 32.0.sp),
                                  ),
                                  IconButton(
                                    onPressed: notifier.switchCamera,
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.black26,
                                      foregroundColor: Colors.white,
                                      iconSize: 20.0.sp,
                                    ),
                                    icon: const Icon(
                                        Icons.flip_camera_ios_outlined),
                                  ),
                                ],
                              ),

                              8.0.verticalSpace,

                              /// The Footer Texts
                              FilledButton(
                                onPressed: () {
                                  showModalBottomSheet(
                                    context: context,
                                    enableDrag: false,
                                    useSafeArea: true,
                                    showDragHandle: true,
                                    isScrollControlled: true,
                                    builder: (_) =>
                                        const ProblemWithScanningModal(),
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

                Positioned.fromRect(
                  key: _cutoutKey,
                  rect: Rect.fromLTRB(18.0, 253.8, 342.0, 456.3),
                  child: GestureDetector(
                    onTap: () => notifier.captureAndCrop(context, _cutoutKey),
                    child: SizedBox.fromSize(
                      size: Rect.fromLTRB(18.0, 253.8, 342.0, 456.3).size,
                      child:
                          Container(color: Colors.red.withValues(alpha: .02)),
                    ),
                  ),
                )
              ],
            );
          },
        );
      }),
    );
  }
}
