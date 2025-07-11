import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../pages/help_feed/page.dart';
import '../../utils/providers.dart';
import '../home_screen/customer/screen.dart';
import '../home_screen/vendor/screen.dart';
import '../orders_screen/customer/screen.dart';
import '../orders_screen/vendor/screen.dart';
import '../search_screen/search_screen.dart';
import 'provider.dart';
import 'tab_icon_with_badge.dart';

class NavigationScreen extends ConsumerWidget {
  const NavigationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentPageIndex = ref.watch(navigationScreenProvider);
    final notifier = ref.read(navigationScreenProvider.notifier);
    final role = ref.watch(userProfileProvider)!.roleNames.first;

    final screens = role.isCurrentUserCustomer
        ? <Widget>[
            const CustomerHomeScreen(),
            const SearchScreen(),
            const Scaffold(),
            const HelpFeedPage(),
            const CustomerOrdersScreen(),
          ]
        : <Widget>[
            const VendorHomeScreen(),
            const SearchScreen(),
            const Placeholder(),
            const HelpFeedPage(),
            const VendorOrdersScreen(),
          ];

    final colorFilter = ColorFilter.mode(epicBlue, BlendMode.srcIn);

    return PopScope(
      canPop: currentPageIndex == 0,
      onPopInvokedWithResult: (_, __) => notifier.updatePageIndex(0),
      child: Scaffold(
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
        floatingActionButton: currentPageIndex == 13
            ? null
            : FloatingActionButton(
                onPressed: () => notifier.showPostBottomSheet(context),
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
          onTap: (index) => notifier.updatePageIndex(index, context),
          currentIndex: currentPageIndex,
          elevation: 12.0,
          backgroundColor: Colors.white,
          selectedItemColor: epicBlue,
          type: BottomNavigationBarType.fixed,
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
          selectedLabelStyle: TextStyle(
            height: 1.4,
            fontSize: 13.0.spMin,
            fontWeight: FontWeight.w500,
          ),
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: SvgPicture.asset(Work4MeSvgAssets.home),
              activeIcon: SvgPicture.asset(Work4MeSvgAssets.homeFill,
                  colorFilter: colorFilter),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.grid_view),
              activeIcon: Icon(Icons.grid_view_rounded, color: epicBlue),
              label: 'Services',
            ),
            BottomNavigationBarItem(
              icon: SizedBox(height: 18.0.h),
              label: 'Post',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.groups_outlined),
              activeIcon: Icon(
                Icons.groups,
                color: epicBlue,
              ),
              label: 'Community',
            ),
            BottomNavigationBarItem(
              icon: TabIconWithBadge(
                icon: SvgPicture.asset(Work4MeSvgAssets.calendar),
              ),
              activeIcon: TabIconWithBadge(
                icon: SvgPicture.asset(
                  Work4MeSvgAssets.calendarFill,
                  colorFilter: colorFilter,
                ),
              ),
              label: 'Orders',
            ),
          ],
        ),
      ),
    );
  }
}