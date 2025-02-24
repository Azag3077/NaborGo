import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import 'components/page_indicator.dart';
import 'components/page_view_content.dart';
import 'provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  static const routeName = 'onboarding';

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();

  @override
  void initState() {
    super.initState();
    final notifier = ref.read(onboardingPageProvider.notifier);
    _pageController.addListener(notifier.updatePage);
    notifier.initialize(_pageController);
  }

  @override
  void dispose() {
    final notifier = ref.read(onboardingPageProvider.notifier);
    _pageController.removeListener(notifier.updatePage);
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingPageProvider);
    final notifier = ref.read(onboardingPageProvider.notifier);

    final height = MediaQuery.sizeOf(context).height;
    final h2 = height * .55;

    return PopScope(
      canPop: state.index == 0,
      onPopInvokedWithResult: (_, __) => notifier.onPrevious(),
      child: Scaffold(
        backgroundColor: whiteText,
        appBar: AppBar(toolbarHeight: 0),
        body: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            CustomPaint(
              painter: Painter(top: h2),
              child: Column(
                children: <Widget>[
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: notifier.onPageChanged,
                      children: <Widget>[
                        PageViewContent(
                          imageHeight: h2,
                          imageBackgroundColor: onboardingColor1,
                          image: ImageAssetNames.onboardingImage1,
                          title: Work4MeText.onboardingTitle1,
                          subtitle: Work4MeText.onboardingSubtitle1,
                        ),
                        PageViewContent(
                          imageHeight: h2,
                          imageBackgroundColor: onboardingColor2,
                          image: ImageAssetNames.onboardingImage2,
                          title: Work4MeText.onboardingTitle2,
                          subtitle: Work4MeText.onboardingSubtitle2,
                        ),
                        PageViewContent(
                          imageHeight: h2,
                          imageBackgroundColor: onboardingColor3,
                          image: ImageAssetNames.onboardingImage3,
                          title: Work4MeText.onboardingTitle3,
                          subtitle: Work4MeText.onboardingSubtitle3,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => notifier.onNext(context),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      fixedSize: Size.square(80.0.w),
                    ),
                    icon: Image.asset(ImageAssetNames.arrowRight),
                  ),
                  24.0.verticalSpace,
                ],
              ),
            ),
            if (state.index != 2)
              Positioned(
                top: 0,
                right: 0,
                child: TextButton(
                  onPressed: () => notifier.onSkip(context),
                  child: Text(
                    'Skip',
                    style: TextStyle(color: grey),
                  ),
                ),
              ),
            Positioned(
              top: h2 + 24.0.h,
              child: PageIndicator(
                length: 3,
                currentPosition: state.page,
              ),
            ),
            24.0.verticalSpace,
          ],
        ),
      ),
    );
  }
}

class Painter extends CustomPainter {
  Painter({
    super.repaint,
    required this.top,
  });
  final double top;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = epicBlue;

    final rect = Rect.fromLTWH(-283.0.w, top, 960.0.w, 960.0.h);
    canvas.drawOval(rect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
