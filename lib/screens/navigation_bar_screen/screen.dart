import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../data/enums.dart';
import '../../data/models/user.dart';
import '../../data/network/api_services/terms.dart';
import '../../data/network/api_services/user.dart';
import '../../data/network/dio_client.dart';
import '../../pages/help_feed/page.dart';
import '../../pages/login/page.dart';
import '../../pages/notification/page.dart';
import '../../pages/order_details/regular/customer/unread_chat_count_notifier.dart';
import '../../pages/orders/page.dart';
import '../../pages/terms_acceptance/terms_acceptance_screen.dart';
import '../../pages/wallet/page.dart';
import '../../routers/router.dart';
import '../../utils/providers.dart';
import '../home_screen/customer/screen.dart';
import '../home_screen/vendor/screen.dart';
import '../../components/permission_gate.dart';
import 'components/bottom_nav_bar_item.dart';
import 'provider.dart';
import 'bottom_nav_visibility_provider.dart';

class NavigationScreen extends ConsumerStatefulWidget {
  const NavigationScreen({super.key});

  @override
  ConsumerState<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends ConsumerState<NavigationScreen>
    with WidgetsBindingObserver {
  bool _hasCheckedTerms =
      false; // Track if we've already checked terms this session

  void _setActiveRoleDeferred(Role? role) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(activeUserRoleProvider.notifier).state = role;
    });
  }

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

      if (ref.exists(unreadOrderChatCountProvider)) {
        final notifier = ref.read(unreadOrderChatCountProvider.notifier);
        notifier.loadFromStorage();
      }
    }
    super.didChangeAppLifecycleState(state);
  }

  Future<void> _checkAndRestoreUser() async {
    final user = ref.read(userProfileProvider);

    if (user != null) {
      final resolvedRole = await _resolveActiveRole(user);
      _setActiveRoleDeferred(resolvedRole);
      // User is already loaded, check terms if not already checked
      if (!_hasCheckedTerms) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _checkTermsUpdate(resolvedRole);
        });
      }
      return;
    }

    try {
      final storedUser = await UserProfile.fromStorage;

      if (storedUser != null && mounted) {
        // User found in storage, restore to provider
        ref.read(userProfileProvider.notifier).state = storedUser;
        final resolvedRole = await _resolveActiveRole(storedUser);
        _setActiveRoleDeferred(resolvedRole);

        // Check terms after user is restored
        if (!_hasCheckedTerms) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _checkTermsUpdate(resolvedRole);
          });
        }
      } else if (DioClient.tokens != null) {
        // User not in storage but tokens exist
        // Token is still valid, just show loading state - user will be loaded by API calls
        debugPrint(
            '[NavScreen] User not in storage but tokens exist, will rely on API to restore user');
        // Don't logout - the app will function and user profile will be fetched when needed
        // The token is valid and interceptor will handle any issues
      } else {
        // No user and no tokens, redirect to login
        await _logout();
      }
    } catch (e) {
      // Error occurred, clear auth and go to login
      await _logout();
    }
  }

  Future<Role> _resolveActiveRole(UserProfile user) async {
    if (user.roleNames.isEmpty) {
      return Role.customer;
    }

    if (user.roleNames.length == 1 || user.isGuest) {
      return user.roleNames.first;
    }

    final response = await UserApiService.getLastViewedRole();
    final apiRole = response.data;
    final resolvedRole =
        apiRole != null && user.roleNames.contains(apiRole)
            ? apiRole
            : user.roleNames.first;

    return resolvedRole;
  }

  Future<void> _checkTermsUpdate(Role userRole) async {
    if (!mounted || _hasCheckedTerms) return;

    _hasCheckedTerms = true; // Mark as checked to prevent duplicate checks

    // Get terms status based on user role
    final response = userRole.isVendor
        ? await TermsController.getVendorTermsStatus()
        : await TermsController.getCustomerTermsStatus();

    if (response.hasError) {
      // If we can't check terms, allow to proceed (fail open)
      debugPrint('Failed to check terms status: ${response.error?.message}');
      return;
    }

    final termsStatus = response.data!;

    if (termsStatus.requiresUpdate) {
      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TermsAcceptanceScreen(
            termsStatus: termsStatus,
            userRole: userRole,
          ),
        ),
      );
    }
  }

  Future<void> _logout() async {
    await DioClient().clearToken();
    _setActiveRoleDeferred(null);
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

    final resolvedRole = ref.watch(activeUserRoleProvider);
    if (user.roleNames.length > 1 && resolvedRole == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final role = resolvedRole ?? user.roleNames.first;

    int? badgeCount;
    final badgeCountAsync = ref.watch(orderDetailsUnreadCountProvider);

    if (!user.isGuest) {
      badgeCount = badgeCountAsync.valueOrNull;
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
        extendBody: true,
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
                child: IgnorePointer(
                  ignoring: !isBottomNavVisible,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: isBottomNavVisible ? 1.0 : 0.0,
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
                            color: epicBlue,
                            width: 3.0.w,
                          ),
                        ),
                        child: Icon(
                          Icons.add_circle,
                          size: 32.0.sp,
                          color: epicBlue,
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : null,
        bottomNavigationBar: AnimatedSlide(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          offset: isBottomNavVisible ? Offset.zero : const Offset(0, 1),
          child: IgnorePointer(
            ignoring: !isBottomNavVisible,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: isBottomNavVisible ? 1.0 : 0.0,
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
        ),
      ),
    );
  }
}
