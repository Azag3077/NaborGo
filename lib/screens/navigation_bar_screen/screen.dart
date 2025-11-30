import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../data/models/user.dart';
import '../../data/network/dio_client.dart';
import '../../pages/help_feed/page.dart';
import '../../pages/login/page.dart';
import '../../pages/notification/page.dart';
import '../../pages/order_details/regular/customer/unread_chat_count_notifier.dart';
import '../../pages/orders/page.dart';
import '../../pages/wallet/page.dart';
import '../../routers/router.dart';
import '../../utils/providers.dart';
import '../home_screen/customer/screen.dart';
import '../home_screen/vendor/screen.dart';
import '../../components/permission_gate.dart';
import 'components/bottom_nav_bar_item.dart';
import 'provider.dart';
import 'unattended_order_count_notifier.dart';
import 'bottom_nav_visibility_provider.dart';

class NavigationScreen extends ConsumerStatefulWidget {
  const NavigationScreen({super.key});

  @override
  ConsumerState<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends ConsumerState<NavigationScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAndRestoreUser();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (mounted && state == AppLifecycleState.resumed) {
      _checkAndRestoreUser();
      
      if (ref.exists(unattendedOrderCountProvider)) {
        final notifier = ref.read(unattendedOrderCountProvider.notifier);
        notifier.loadFromStorage();
      }

      if (ref.exists(unreadOrderChatCountProvider)) {
        final notifier = ref.read(unreadOrderChatCountProvider.notifier);
        notifier.loadFromStorage();
      }
    }
    super.didChangeAppLifecycleState(state);
  }

  Future<void> _checkAndRestoreUser() async {
    final user = ref.read(userProfileProvider);
    
    if (user != null) return; // User is already loaded
    
    try {
      final storedUser = await UserProfile.fromStorage;
      
      if (storedUser != null && mounted) {
        // User found in storage, restore to provider
        ref.read(userProfileProvider.notifier).state = storedUser;
      } else if (DioClient.tokens != null) {
        // User not in storage but tokens exist, try refreshing token
        try {
          await DioClient.refreshToken(forceRefresh: true);
          final restoredUser = await UserProfile.fromStorage;
          
          if (restoredUser != null && mounted) {
            ref.read(userProfileProvider.notifier).state = restoredUser;
          } else {
            // Token refresh didn't help, clear and logout
            await _logout();
          }
        } catch (e) {
          // Token refresh failed, clear and logout
          await _logout();
        }
      } else {
        // No user and no tokens, redirect to login
        await _logout();
      }
    } catch (e) {
      // Error occurred, clear auth and go to login
      await _logout();
    }
  }

  Future<void> _logout() async {
    await DioClient().clearToken();
    if (mounted) {
      pushNamedAndRemoveUntil(context, LoginScreen.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPageIndex = ref.watch(navigationScreenProvider);
    final notifier = ref.read(navigationScreenProvider.notifier);
    final user = ref.watch(userProfileProvider);
    final isBottomNavVisible = ref.watch(bottomNavVisibilityProvider);
    
    // Show loading while user is being restored
    if (user == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    final role = user.roleNames.first;

    int? badgeCount;
    final badgeState = ref.watch(unattendedOrderCountProvider);

    if (!user.isGuest) {
      badgeCount = badgeState.count;
    }

    final screens = role.isCurrentUserCustomer
        ? <Widget>[
            const CustomerHomeScreen(),
            const HelpFeedPage(3),
            const Placeholder(),
            const OrdersPage(isCustomer: true),
            const NotificationPage(),
          ]
        : <Widget>[
            const VendorHomeScreen(),
            const HelpFeedPage(2),
            const WalletPage(),
            const OrdersPage(isCustomer: false),
            const NotificationPage(),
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
          child: PermissionGate(
            child: screens[currentPageIndex],
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: role.isCurrentUserCustomer
            ? AnimatedSlide(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                offset: isBottomNavVisible ? Offset.zero : const Offset(0, 2),
                child: FloatingActionButton(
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
              )
            : null,
        bottomNavigationBar: AnimatedSlide(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          offset: isBottomNavVisible ? Offset.zero : const Offset(0, 2),
          child: SafeArea(
            child: BottomNavigationBar(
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
            if (role.isCurrentUserCustomer) ...[
              CustomBottomNavBarItem(
                label: 'Home',
                icon: Work4MeSvgAssets.homeOutline,
                activeIcon: Work4MeSvgAssets.homeFill,
              ),
              CustomBottomNavBarItem(
                label: 'Community',
                icon: Work4MeSvgAssets.groupsOutline,
                activeIcon: Work4MeSvgAssets.groupsFill,
              ),
              const BottomNavigationBarItem(
                icon: Icon(null),
                label: 'Post',
              ),
              CustomBottomNavBarItem(
                label: 'Orders',
                icon: Work4MeSvgAssets.orderOutline,
                activeIcon: Work4MeSvgAssets.orderFill,
                badge: badgeCount,
              ),
              CustomBottomNavBarItem(
                label: 'Notifications',
                icon: Work4MeSvgAssets.notificationOutline,
                activeIcon: Work4MeSvgAssets.notificationFill,
              ),
            ] else ...[
              CustomBottomNavBarItem(
                label: 'Home',
                icon: Work4MeSvgAssets.homeOutline,
                activeIcon: Work4MeSvgAssets.homeFill,
              ),
              CustomBottomNavBarItem(
                label: 'Community',
                icon: Work4MeSvgAssets.groupsOutline,
                activeIcon: Work4MeSvgAssets.groupsFill,
              ),
              CustomBottomNavBarItem(
                label: 'Earnings',
                icon: Work4MeSvgAssets.walletOutline,
                activeIcon: Work4MeSvgAssets.walletFill,
              ),
              CustomBottomNavBarItem(
                label: 'Orders',
                icon: Work4MeSvgAssets.orderOutline,
                activeIcon: Work4MeSvgAssets.orderFill,
                badge: badgeCount,
              ),
              CustomBottomNavBarItem(
                label: 'Notifications',
                icon: Work4MeSvgAssets.notificationOutline,
                activeIcon: Work4MeSvgAssets.notificationFill,
              ),
            ]
          ],
            ),
              ),
            ),
          ),
    );
  }
}
