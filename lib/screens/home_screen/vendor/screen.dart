import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/error_banner.dart';
import '../../../components/network_error_widget.dart';
import '../../../components/scrollview.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../core/services/ads_handler.dart';
import '../../../data/models/ad.dart';
import '../../../main.dart';
import '../../../pages/current_vendor_profile/provider.dart';
import '../../../pages/help_feed/community/provider.dart';
import '../../../pages/help_feed/components/card.dart';
import '../../../pages/post_and_regular_order_details/providers.dart';
import '../../../pages/unauthenticated/page.dart';
import '../../../utils/providers.dart';
import '../ad_provider.dart';
import '../ad_skeleton.dart';
import '../components/app_bar.dart';
import '../components/earn_by_helping_banner.dart';
import '../components/loading_shimmer.dart';
import '../customer/components/pending_action_banner.dart';
import '../customer/components/swiper.dart';
import '../customer/provider.dart';
import 'components/announcement_container.dart';
import 'components/my_activities.dart';
import 'components/my_earnings.dart';
import 'components/my_orders.dart';
import 'provider.dart';

class VendorHomeScreen extends ConsumerStatefulWidget {
  const VendorHomeScreen({super.key});

  @override
  ConsumerState<VendorHomeScreen> createState() => _VendorHomeScreenState();
}

class _VendorHomeScreenState extends ConsumerState<VendorHomeScreen>
    with RouteAware, WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh documents when app comes back to foreground
      ref.read(vendorHomePageProvider).refreshState(false);
    }
  }

  @override
  void didPopNext() {
    // Refresh when navigating back to this screen
    ref.read(vendorHomePageProvider).refreshState(false);
  }

  @override
  Widget build(BuildContext context) {
    final userProfile = ref.watch(userProfileProvider)!;

    // Guest users can't access vendor-specific features
    if (userProfile.isGuest) {
      return const Scaffold(
        body: Center(
          child: UnAuthenticatedPage('access vendor features'),
        ),
      );
    }

    final mainNotifier = ref.read(vendorHomePageProvider);
    final pendingActionAsync = ref.watch(pendingActionsProvider);
    final docAsync = ref.watch(vendorDocumentFutureProvider);
    final statAsync = ref.watch(vendorStatisticsFutureProvider);
    final commAsync = ref.watch(communityTabProvider);
    final vendorProfileAsync = ref.watch(currentVendorProfilePageProvider);

    final commNotifier = ref.read(communityTabProvider.notifier);
    final statNotifier = ref.read(vendorStatisticsFutureProvider.notifier);

    // Check if there's an error but we have cached data
    final hasStatErrorWithData =
        statAsync.hasValue && statNotifier.lastError != null;
    final hasCommErrorWithData =
        commAsync.hasValue && commNotifier.lastError != null;
    final hasAnyErrorWithData = hasStatErrorWithData || hasCommErrorWithData;

    // Determine availability from vendor services
    final hasActiveService = vendorProfileAsync.value?.vendorServices
            .any((service) => service.isActive) ??
        true;

    return Scaffold(
      appBar: VendorHomeAppBar(
        toolbarHeight: 72.0.h,
        firstname: userProfile.firstName,
        imageUrl: userProfile.photoFileUri,
        onProfile: () => mainNotifier.onProfile(context),
        onBellIcon: () => mainNotifier.onBellIcon(context),
        isActive: hasActiveService,
      ),
      body: Builder(
        builder: (BuildContext context) {
          final asyncValues = [docAsync, statAsync, commAsync];
          final anyIsLoading = asyncValues.any((e) => e.isLoading);
          final allHasValue = asyncValues.every((e) => e.hasValue);
          final anyHasError = asyncValues.any((e) => e.hasError);

          // Show loading shimmer only if we don't have any data yet
          if (anyIsLoading && !allHasValue && !hasAnyErrorWithData) {
            return const CustomerHomeLoadingShimmer();
          }

          // Only show full error screen if we don't have cached data AND no banner to show
          if (anyHasError &&
              !anyIsLoading &&
              !hasAnyErrorWithData &&
              !allHasValue) {
            final asyncValue = asyncValues.firstWhere((e) {
              return e.error != null && e.stackTrace != null;
            });

            return NetworkErrorWidget(
              error: asyncValue.error!,
              stackTrace: asyncValue.stackTrace!,
              actionCallback: mainNotifier.refreshState,
            );
          }

          final pendingAction = pendingActionAsync.valueOrNull;
          final doc = docAsync.value;
          final isDocumentVerified = userProfile.isDocumentVerified == true;
          final stat = statAsync.value!;
          final feeds = commAsync.value!;
            final vendorVisibleFeeds = feeds.data
              .where((feed) => feed.userId != userProfile.id)
              .toList(growable: false);

          return Column(
            children: <Widget>[
              // ====== ERROR BANNER (if cached data exists) ======
              if (hasAnyErrorWithData)
                ErrorBanner(
                  message: getErrorMessage(
                      statNotifier.lastError ?? commNotifier.lastError),
                ),

              Expanded(
                child: PaginatedScrollView(
                  data: vendorVisibleFeeds,
                  totalCount: feeds.totalCount,
                  onFetch: commNotifier.onFetch,
                  onRefresh: mainNotifier.refreshState,
                  padding: EdgeInsets.fromLTRB(6.0.w, 0, 6.0.w, 80.0.h),
                  slivers: <Widget>[
                    /// Pending action - only show if we have valid data
                    if (pendingAction != null && pendingAction.id.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.only(top: 12.0.h),
                          child: PendingActionBanner(
                            currentUserId: userProfile.id,
                            order: pendingAction,
                            activeOrderId:
                                ref.watch(activeOrderDetailsIdProvider),
                            onViewOrder: () => mainNotifier.onViewOrder(
                                context, pendingAction),
                            onCancelOrder: () => mainNotifier.onCancelOrder(
                                context, pendingAction.id),
                            onDismiss: () => mainNotifier
                                .onDismissCompletedOrder(pendingAction.id),
                          ),
                        ),
                      ),
                    // Pending action - only show "All Caught Up" if documents are verified
                    if (pendingActionAsync.hasValue &&
                        pendingAction == null &&
                        (doc?.status.isApproved == true || isDocumentVerified))
                      const SliverToBoxAdapter(child: VendorNoOrdersBanner()),
                    // ====== ADVERT (SwiperView) ======
                    (() {
                      final AsyncValue<List<AdDto>> asyncAds =
                          ref.watch(homeSwiperAdsProvider);
                      return asyncAds.when(
                        loading: () => SliverToBoxAdapter(
                            child: AdSkeleton(height: 140.0.h)),
                        error: (Object err, StackTrace st) =>
                            const SliverToBoxAdapter(child: SizedBox.shrink()),
                        data: (List<AdDto> ads) {
                          if (ads.isEmpty) {
                            return const SliverToBoxAdapter(
                                child: SizedBox.shrink());
                          }

                          final List<Widget> children = ads
                              .map((AdDto ad) => AdCard(
                                  ad: ad,
                                  onTap: () => handleAdTap(context, ad)))
                              .toList(growable: false);

                          return SwiperView(children: children, ads: ads);
                        },
                      );
                    })(),
                    /// Announcement, MyOrders, MyEarnings, & MyActivities widget
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16.0.w, 8.0.h, 16.0.w, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            // Show banner when doc is null (NotFound) or when doc exists
                            // This ensures vendors see the verification banner even if they haven't started
                            AnnouncementContainer(
                              doc: doc,
                              isDocumentVerified: isDocumentVerified,
                              userId: userProfile.id,
                              onPressed: () =>
                                  mainNotifier.onAnnouncement(context, doc),
                            ),

                            /// My Orders
                            MyOrdersView(
                              counts: stat.counts,
                              onCompleted: mainNotifier.onCompleted,
                              onOngoing: mainNotifier.onOngoing,
                              onPending: mainNotifier.onPending,
                            ),
                            14.0.verticalSpace,

                            /// My Earnings
                            MyEarningsView(
                              earnings: stat.earnings,
                              onThisYear: mainNotifier.onThisYear,
                              onThisMonth: mainNotifier.onThisMonth,
                              onThisWeek: mainNotifier.onThisWeek,
                            ),
                            14.0.verticalSpace,

                            /// Other vendors activities
                            MyActivitiesView(activities: stat.activities),
                          ],
                        ),
                      ),
                    ),

                    /// Earn by helping widget
                    SliverToBoxAdapter(
                      child: EarnByHelpingBanner(
                        onExplore: mainNotifier.onExplore,
                      ),
                    ),
                    SliverToBoxAdapter(child: 12.0.verticalSpace),

                    /// Feeds empty state
                    if (vendorVisibleFeeds.isEmpty)
                      SliverToBoxAdapter(
                        child: Center(
                          child: Column(
                            spacing: 8.0.h,
                            children: <Widget>[
                              24.verticalSpace,
                              Image.asset(ImageAssetNames.emptyFeed),
                              Text(
                                'Your feed is empty',
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 17.0.spMin,
                                ),
                              ),
                              Text(
                                'Find people’s posts to offer help',
                                style: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  fontSize: 14.0.spMin,
                                ),
                              ),
                              FilledButton(
                                onPressed: mainNotifier.onExplore,
                                style: FilledButton.styleFrom(
                                  backgroundColor: epicBlue,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 40.0.w),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8.0.r),
                                  ),
                                ),
                                child: Row(
                                  spacing: 8.0.w,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Image.asset(
                                      ImageAssetNames.postEdit,
                                      width: 20.0.w,
                                    ),
                                    const Text('Explore posts'),
                                  ],
                                ),
                              ),
                              24.verticalSpace,
                            ],
                          ),
                        ),
                      )
                  ],
                  itemBuilder: (context, int index) {
                    final details = vendorVisibleFeeds.elementAt(index);

                    return ViewerTaskDetailsCard(
                      taskDetails: details,
                      onPressed: () => commNotifier.onPressed(context, details),
                      onThreeDot: () => commNotifier.onMoreOption(
                          context, details, false, false),
                      onShare: () => commNotifier.onShare(
                          context, details.id, details.title),
                      onOfferHelp: () =>
                          commNotifier.onOfferHelp(context, details.id),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class VendorNoOrdersBanner extends StatelessWidget {
  const VendorNoOrdersBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF10B981).withValues(alpha: 0.06),
              Colors.white,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: const Color(0xFF10B981).withValues(alpha: 0.15),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF10B981).withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
          child: Row(
            children: [
              // Icon with gradient background
              Container(
                width: 52.w,
                height: 52.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF10B981),
                      const Color(0xFF059669),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF10B981).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 26.sp,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 16.w),
              // Texts
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // tiny pill
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        'All Caught Up',
                        style: TextStyle(
                          color: const Color(0xFF059669),
                          fontWeight: FontWeight.w700,
                          fontSize: 10.spMin,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      "You're All Set!",
                      style: TextStyle(
                        fontSize: 16.spMin,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF111827),
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      "No pending orders. We'll notify you when a customer requests your service.",
                      style: TextStyle(
                        color: const Color(0xFF6B7280),
                        height: 1.4,
                        fontSize: 13.spMin,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
