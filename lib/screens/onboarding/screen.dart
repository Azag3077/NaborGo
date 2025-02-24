import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../routers/app_routes.dart';
import 'components/page_indicator.dart';
import 'components/page_view_content.dart';

final _currentIndexProvider = StateProvider.autoDispose<int>((ref) => 0);
final _pageProvider = StateProvider.autoDispose<double>((ref) => 0);

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  final _duration = const Duration(milliseconds: 500);
  final _curve = Curves.ease;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() =>
        ref.read(_pageProvider.notifier).state = _pageController.page ?? 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(_currentIndexProvider);
    final page = ref.watch(_pageProvider);

    return PopScope(
      canPop: currentIndex == 0,
      onPopInvoked: (_) => _onPrevious(),
      child: Scaffold(
        backgroundColor: whiteText,
        appBar: AppBar(toolbarHeight: 0),
        body: Column(
          children: <Widget>[
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) =>
                    ref.read(_currentIndexProvider.notifier).state = index,
                children: <Widget>[
                  PageViewContent(
                    imageBackgroundColor: onboardingColor1,
                    image: Work4MeAssetsPath.onboardingImage1,
                    title: Work4MeText.onboardingTitle1,
                    subtitle: Work4MeText.onboardingSubtitle1,
                  ),
                  PageViewContent(
                    imageBackgroundColor: onboardingColor2,
                    image: Work4MeAssetsPath.onboardingImage2,
                    title: Work4MeText.onboardingTitle2,
                    subtitle: Work4MeText.onboardingSubtitle2,
                  ),
                  PageViewContent(
                    imageBackgroundColor: onboardingColor3,
                    image: Work4MeAssetsPath.onboardingImage3,
                    title: Work4MeText.onboardingTitle3,
                    subtitle: Work4MeText.onboardingSubtitle3,
                  ),
                ],
              ),
            ),
            // Padding(
            //   padding: EdgeInsets.all(20.0.sp),
            //   child: Row(
            //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //     children: <Widget>[
            //       TextButton(
            //         onPressed: _onSkip,
            //         style: TextButton.styleFrom(
            //           foregroundColor: hintColor,
            //         ),
            //         child: const Text(Work4MeText.onboardingSkip),
            //       ),
            //       FilledButton(
            //         onPressed: _onNext,
            //         style: FilledButton.styleFrom(
            //           backgroundColor: epicBlueSecondary,
            //           foregroundColor: epicBlue,
            //         ),
            //         child: const Text(Work4MeText.onboardingNext),
            //       ),
            //     ],
            //   ),
            // ),
            CustomPaint(
              painter: Painter(),
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Column(
                  children: <Widget>[
                    24.0.verticalSpace,
                    PageIndicator(
                      length: 3,
                      currentPosition: page,
                    ),
                    24.0.verticalSpace,
                    Azag(
                      active: 'Nearby',
                      texts: ['Your ', 'Nearby', ' Services'],
                    ),
                    24.0.verticalSpace,
                    Text(
                      'Effortlessly find and connect with '
                      'the best local service providers in your area.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16.0.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox.square(
                      dimension: 80.0.w,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: Image.asset(ImageAssetNames.arrowRight),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onNext() {
    final index = ref.read(_currentIndexProvider);

    if (index == 2) {
      _onSkip();
    } else {
      _pageController.nextPage(duration: _duration, curve: _curve);
    }
  }

  void _onPrevious() =>
      _pageController.previousPage(duration: _duration, curve: _curve);

  void _onSkip() => pushNamed(context, AppRoutes.selectUserType.routeName);
}

class Azag extends StatelessWidget {
  const Azag({
    super.key,
    required this.texts,
    required this.active,
  });

  final List<String> texts;
  final String active;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: texts.map(
          (text) {
            return TextSpan(
                text: text,
                style: TextStyle(
                  fontSize: 28.0.sp,
                  fontWeight: FontWeight.w600,
                  color:
                      text == active ? const Color(0xFFF29303) : Colors.white,
                ));
          },
        ).toList(),
      ),
    );
  }
}

class Painter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    final paint = Paint()..color = epicBlue;
    final height = 25.0.h;

    path.moveTo(0, height);
    // path.cubicTo(
    //   size.width * .4,
    //   -height * .3,
    //   size.width * .6,
    //   -height * .3,
    //   size.width,
    //   height * .9,
    // );
    path.cubicTo(
      size.width * 0.25,
      -height * 0.3,
      size.width * 0.5,
      0,
      size.width * 0.75,
      -height * 0.3,
    );
    path.cubicTo(
      size.width * 0.9,
      height * 0.2,
      size.width,
      0,
      size.width,
      height * .8,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
