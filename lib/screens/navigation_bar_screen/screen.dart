import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../data/enums.dart';
import '../../pages/account/customer/page.dart';
import '../../pages/account/vendor/page.dart';
import '../../pages/chat_list/page.dart';
import '../../pages/post_request/page.dart';
import '../../utils/providers.dart';
import '../home_screen/customer/screen.dart';
import '../home_screen/vendor/screen.dart';
import '../orders_screen/customer/screen.dart';
import '../orders_screen/vendor/screen.dart';
import 'provider.dart';

class NavigationScreen extends ConsumerWidget {
  const NavigationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentPageIndex = ref.watch(navigationScreenProvider);
    final notifier = ref.read(navigationScreenProvider.notifier);
    final role = ref.watch(userProfileProvider)!.roleNames.first;

    final screens = role == Role.customer
        ? <Widget>[
            const CustomerHomeScreen(),
            const ChatListScreen(),
            const PostRequestPage(),
            const CustomerOrdersScreen(),
            const CustomerAccountScreen(),
          ]
        : <Widget>[
            const VendorHomeScreen(),
            const ChatListScreen(),
            const Placeholder(),
            const VendorOrdersScreen(),
            const VendorProfileScreen(),
          ];

    final colorFilter = ColorFilter.mode(epicBlue, BlendMode.srcIn);

    return PopScope(
      canPop: currentPageIndex == 0,
      onPopInvokedWithResult: (_, __) => notifier.updatePageIndex(0),
      child: Scaffold(
        // resizeToAvoidBottomInset: false,
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          child: screens[currentPageIndex],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: MediaQuery.of(context).viewInsets.bottom != 0
            ? null
            : FloatingActionButton(
                onPressed: () => notifier.updatePageIndex(2),
                elevation: 0,
                backgroundColor: Colors.white,
                heroTag: 'bottom-nav-button-tag',
                shape: const CircleBorder(),
                child: Container(
                  padding: EdgeInsets.all(4.0.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[
                      if (currentPageIndex == 2)
                        BoxShadow(
                          offset: const Offset(0, 4.0),
                          blurRadius: 7.0,
                          spreadRadius: 7.0,
                          color: epicBlue.withValues(alpha: .15),
                        ),
                    ],
                    border: Border.all(
                      color: currentPageIndex == 2
                          ? epicBlue
                          : const Color(0xFF2B2B2B),
                      width: 3.0.w,
                    ),
                  ),
                  child: Icon(
                    Icons.add_circle,
                    size: 32.0.sp,
                    color: currentPageIndex == 2
                        ? epicBlue
                        : const Color(0xFF2B2B2B),
                  ),
                ),
              ),
        bottomNavigationBar: BottomNavigationBar(
          onTap: notifier.updatePageIndex,
          currentIndex: currentPageIndex,
          elevation: 12.0,
          backgroundColor: Colors.white,
          selectedItemColor: epicBlue,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(height: 1.4),
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: SvgPicture.asset(Work4MeSvgAssets.home),
              activeIcon: SvgPicture.asset(Work4MeSvgAssets.home,
                  colorFilter: colorFilter),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(Work4MeSvgAssets.chatsBubble),
              activeIcon: SvgPicture.asset(Work4MeSvgAssets.chatsBubble,
                  colorFilter: colorFilter),
              label: 'Chat',
            ),
            BottomNavigationBarItem(
              icon: SizedBox(height: 18.0.h),
              label: 'Post',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(Work4MeSvgAssets.calendar),
              activeIcon: SvgPicture.asset(Work4MeSvgAssets.calendar,
                  colorFilter: colorFilter),
              label: 'Orders',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(Work4MeSvgAssets.account),
              activeIcon: SvgPicture.asset(Work4MeSvgAssets.account,
                  colorFilter: colorFilter),
              label: 'Account',
            ),
          ],
        ),
      ),
    );
  }
}
