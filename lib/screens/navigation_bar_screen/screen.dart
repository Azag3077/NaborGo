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
                child: Container(
                  width: 64.w,
                  height: 64.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: currentPageIndex == 2
                        ? LinearGradient(
                            colors: [
                              epicBlue,
                              epicBlue.withValues(alpha: 0.85),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: currentPageIndex == 2 ? null : Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: (currentPageIndex == 2 ? epicBlue : Colors.black)
                            .withValues(alpha: currentPageIndex == 2 ? 0.3 : 0.12),
                        blurRadius: currentPageIndex == 2 ? 16 : 12,
                        offset: Offset(0, currentPageIndex == 2 ? 6 : 4),
                        spreadRadius: currentPageIndex == 2 ? 1 : 0,
                      ),
                    ],
                  ),
                  child: FloatingActionButton(
                    onPressed: () => notifier.showPostBottomSheet(context),
                    elevation: 0,
                    backgroundColor: Colors.transparent,
                    heroTag: 'bottom-nav-button-tag',
                    shape: const CircleBorder(),
                    child: Icon(
                      Icons.add_rounded,
                      size: 32.0.sp,
                      color: currentPageIndex == 2
                          ? Colors.white
                          : epicBlue,
                      weight: 700,
                    ),
                  ),
                ),
              )
            : null,
        bottomNavigationBar: AnimatedSlide(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          offset: isBottomNavVisible ? Offset.zero : const Offset(0, 2),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: SafeArea(
              child: BottomNavigationBar(
            onTap: (index) => notifier.updatePageIndex(index, context),
            currentIndex: currentPageIndex,
            elevation: 0,
            backgroundColor: Colors.transparent,
            selectedItemColor: epicBlue,
            type: BottomNavigationBarType.fixed,
            showUnselectedLabels: true,
            unselectedLabelStyle: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 11.5.sp,
              letterSpacing: 0.2,
            ),
            selectedLabelStyle: TextStyle(
              height: 1.3,
              fontSize: 12.0.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
            unselectedItemColor: const Color(0xFF9CA3AF),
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
      ),
    );
  }
}
