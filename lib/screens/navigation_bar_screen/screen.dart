import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../data/enums.dart';
import '../../pages/account/customer/page.dart';
import '../../pages/account/vendor/page.dart';
import '../../utils/providers.dart';
import '../home_screen/customer/screen.dart';
import '../home_screen/vendor/screen.dart';
import '../orders_screen/customer/screen.dart';
import '../orders_screen/vendor/screen.dart';
import '../wallet_screen/wallet.dart';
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
            const WalletScreen(),
            const Placeholder(),
            const CustomerOrdersScreen(),
            const CustomerAccountScreen(),
          ]
        : <Widget>[
            const VendorHomeScreen(),
            const WalletScreen(),
            const Placeholder(),
            const VendorOrdersScreen(),
            const VendorProfileScreen(),
          ];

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
        floatingActionButton: FloatingActionButton(
          onPressed: () => notifier.updatePageIndex(2),
          elevation: 0,
          backgroundColor: Colors.white,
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
                color:
                    currentPageIndex == 2 ? epicBlue : const Color(0xFF2B2B2B),
                width: 4.0.w,
              ),
            ),
            child: Icon(
              Icons.add_circle,
              size: 32.0.sp,
              color: currentPageIndex == 2 ? epicBlue : const Color(0xFF2B2B2B),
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
              activeIcon: SvgPicture.asset(Work4MeSvgAssets.homeFill),
              icon: SvgPicture.asset(Work4MeSvgAssets.homeOutline),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              activeIcon: SvgPicture.asset(Work4MeSvgAssets.walletFill),
              icon: SvgPicture.asset(Work4MeSvgAssets.walletOutline),
              label: 'Wallet',
            ),
            BottomNavigationBarItem(
              icon: SizedBox(height: 18.0.h),
              label: 'Post',
            ),
            BottomNavigationBarItem(
              activeIcon: SvgPicture.asset(Work4MeSvgAssets.calendarFill),
              icon: SvgPicture.asset(Work4MeSvgAssets.calendarOutline),
              label: 'Orders',
            ),
            BottomNavigationBarItem(
              activeIcon: SvgPicture.asset(Work4MeSvgAssets.profileFill),
              icon: SvgPicture.asset(Work4MeSvgAssets.profileOutline),
              label: 'Account',
            ),
          ],
        ),
      ),
    );
  }
}
