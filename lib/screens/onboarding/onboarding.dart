import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:work4me_mobile/constants/color_constants.dart';

import '../../constants/asset_path.dart';
import '../../constants/text_constants.dart';
import '../select_user_type_screen/select_user_type_screen.dart';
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
    _pageController.addListener(() =>
        ref.read(_pageProvider.notifier).state = _pageController.page ?? 0);
    super.initState();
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
        appBar: AppBar(
          toolbarHeight: 0,
        ),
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
            Padding(
              padding: EdgeInsets.all(20.0.sp),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  TextButton(
                    onPressed: _onSkip,
                    style: TextButton.styleFrom(
                      foregroundColor: hintColor,
                    ),
                    child: const Text(Work4MeText.onboardingSkip),
                  ),
                  PageIndicator(
                    length: 3,
                    currentPosition: page,
                  ),
                  FilledButton(
                    onPressed: _onNext,
                    style: FilledButton.styleFrom(
                      backgroundColor: epicBlueSecondary,
                      foregroundColor: epicBlue,
                    ),
                    child: const Text(Work4MeText.onboardingNext),
                  ),
                ],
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

  void _onSkip() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SelectUserTypeScreen()),
    );
  }
}
