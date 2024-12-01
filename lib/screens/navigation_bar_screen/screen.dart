import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

import '../../constants/asset_path.dart';
import '../../services/models/user.dart';
import '../../utils/providers.dart';
import '../bookings_screen/bookings.dart';
import '../home_screen/customer/screen.dart';
import '../home_screen/screens/vendor_home_screen.dart';
import '../profile/screens/customer_profile.dart';
import '../profile/screens/vendor_profile.dart';
import '../wallet_screen/wallet.dart';

final _currentPageIndexProvider = StateProvider.autoDispose<int>((ref) => 0);

class NavigationScreen extends ConsumerWidget {
  const NavigationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(positionStreamProvider);
    final currentPageIndex = ref.watch(_currentPageIndexProvider);
    final role = ref.watch(userProfileProvider)!.roleNames.first;

    final screens = role == Role.customer
        ? <Widget>[
            const CustomerHomeScreen(),
            const WalletScreen(),
            const BookingScreen(),
            const CustomerProfileScreen(),
          ]
        : <Widget>[
            const VendorHomeScreen(),
            const WalletScreen(),
            const BookingScreen(),
            const VendorProfileScreen(),
          ];

    return PopScope(
      canPop: currentPageIndex == 0,
      onPopInvoked: (_) =>
          ref.read(_currentPageIndexProvider.notifier).state = 0,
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
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.grey.shade200,
                blurRadius: 5.5,
                spreadRadius: .5,
                offset: const Offset(0.0, -1.0),
              ),
            ],
          ),
          child: NavigationBar(
            elevation: 0,
            selectedIndex: currentPageIndex,
            indicatorColor: Colors.transparent,
            backgroundColor: Colors.white,
            labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
            onDestinationSelected: (int index) =>
                ref.read(_currentPageIndexProvider.notifier).state = index,
            destinations: <NavigationDestination>[
              NavigationDestination(
                selectedIcon: SvgPicture.asset(Work4MeSvgAssets.homeFill),
                icon: SvgPicture.asset(Work4MeSvgAssets.homeOutline),
                label: 'Home',
              ),
              NavigationDestination(
                selectedIcon: SvgPicture.asset(Work4MeSvgAssets.walletFill),
                icon: SvgPicture.asset(Work4MeSvgAssets.walletOutline),
                label: 'Wallet',
              ),
              NavigationDestination(
                selectedIcon: SvgPicture.asset(Work4MeSvgAssets.calendarFill),
                icon: SvgPicture.asset(Work4MeSvgAssets.calendarOutline),
                label: 'Bookings',
              ),
              NavigationDestination(
                selectedIcon: SvgPicture.asset(Work4MeSvgAssets.profileFill),
                icon: SvgPicture.asset(Work4MeSvgAssets.profileOutline),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
