import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

import '../../constants/asset_path.dart';
import '../../data/models/user.dart';
import '../../utils/providers.dart';
import '../home_screen/customer/screen.dart';
import '../home_screen/screens/vendor_home_screen.dart';
import '../orders_screen/customer/screen.dart';
import '../orders_screen/vendor/screen.dart';
import '../profile/screens/customer_profile.dart';
import '../profile/screens/vendor_profile.dart';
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
            const CustomerOrdersScreen(),
            const CustomerProfileScreen(),
          ]
        : <Widget>[
            const VendorHomeScreen(),
            const WalletScreen(),
            const VendorOrdersScreen(),
            const VendorProfileScreen(),
          ];

    return PopScope(
      canPop: currentPageIndex == 0,
      onPopInvoked: (_) => notifier.updatePageIndex(0),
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
            onDestinationSelected: notifier.updatePageIndex,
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
                label: 'Orders',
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
