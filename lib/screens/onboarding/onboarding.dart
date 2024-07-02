import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:work4me_mobile/constants/color_constants.dart';

import '../../constants/asset_path.dart';
import '../select_user_type_screen/select_user_type_screen.dart';

final _currentIndexProvider = StateProvider.autoDispose<int>((ref) => 0);

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageContrller = PageController();

  @override
  void dispose() {
    _pageContrller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(_currentIndexProvider);

    return Scaffold(
      backgroundColor: whiteText,
      body: Column(
        children: <Widget>[
          Expanded(
            child: PageView(
              controller: _pageContrller,
              onPageChanged: (index) =>
                  ref.read(_currentIndexProvider.notifier).state = index,
              children: <Widget>[
                PageViewContent(
                  imageBackgroundColor: onboardingColor1,
                  image: Work4MeAssetsPath.onboardingImage1,
                  title: 'Your Nearby Services',
                  subtitle: 'Effortlessly find and connect with the '
                      'best local service providers in your area.',
                ),
                PageViewContent(
                  imageBackgroundColor: onboardingColor2,
                  image: Work4MeAssetsPath.onboardingImage2,
                  title: 'Find What You Need',
                  subtitle: 'From plumbers to electricians, discover '
                      'a range of services in your neighborhood.',
                ),
                PageViewContent(
                  imageBackgroundColor: onboardingColor3,
                  image: Work4MeAssetsPath.onboardingImage3,
                  title: 'Hassle-Free Booking',
                  subtitle: 'Securely book appointments and have a '
                      'seamless journey from search to service.',
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20.0.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                TextButton(
                  onPressed: _onSkip,
                  style: TextButton.styleFrom(
                    foregroundColor: hintColor,
                  ),
                  child: const Text('Skip'),
                ),
                Row(
                  children: List.generate(3, (index) {
                    return TabPageSelectorIndicator(
                      backgroundColor:
                          index == currentIndex ? epicBlue : hintColor,
                      borderColor: Colors.transparent,
                      size: 8.h,
                    );
                  }),
                ),
                FilledButton(
                  onPressed: _onNext,
                  style: FilledButton.styleFrom(
                    backgroundColor: epicBlueSecondary,
                    foregroundColor: epicBlue,
                  ),
                  child: const Text('Next'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _onNext() {
    final index = ref.read(_currentIndexProvider);

    if (index == 2) {
      _onSkip();
    } else {
      const duration = Duration(milliseconds: 500);
      const curve = Curves.ease;
      _pageContrller.nextPage(duration: duration, curve: curve);
    }
  }

  void _onSkip() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SelectUserTypeScreen()),
    );
  }
}

class PageViewContent extends StatelessWidget {
  const PageViewContent({
    super.key,
    required this.imageBackgroundColor,
    required this.image,
    required this.title,
    required this.subtitle,
  });
  final Color imageBackgroundColor;
  final String image;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.0.h),
      child: Column(
        children: <Widget>[
          Expanded(
            flex: 3,
            child: Container(
              // height: 464.h,
              decoration: BoxDecoration(
                color: imageBackgroundColor,
                borderRadius: BorderRadius.circular(20.0.h),
              ),
              child: Image.asset(image),
            ),
          ),
          Expanded(
            child: Column(
              children: <Widget>[
                SizedBox(height: 20.0.h),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w600,
                    fontFamily: Work4MeAssetsPath.work4MeFont,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
