import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/network_error_widget.dart';
import '../../../components/scrollview.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../main.dart';
import '../../../pages/help_feed/community/provider.dart';
import '../../../pages/help_feed/components/card.dart';
import '../../../utils/providers.dart';
import '../components/app_bar.dart';
import '../components/earn_by_helping_banner.dart';
import '../components/loading_shimmer.dart';
import '../customer/components/pending_action_banner.dart';
import '../customer/components/sticky_header_delegate.dart';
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
    with RouteAware {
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
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() => ref.read(vendorHomePageProvider).refreshState(false);

  @override
  Widget build(BuildContext context) {
    final userProfile = ref.watch(userProfileProvider)!;
    final mainNotifier = ref.read(vendorHomePageProvider);
    final notifier = ref.read(customerHomePageProvider);
    final pendingActionAsync = ref.watch(vendorPendingActionsProvider);
    final docAsync = ref.watch(vendorDocumentFutureProvider);
    final statAsync = ref.watch(vendorStatisticsFutureProvider);
    final commAsync = ref.watch(communityTabProvider);

    final commNotifier = ref.read(communityTabProvider.notifier);

    return Scaffold(
      appBar: VendorHomeAppBar(
        toolbarHeight: 72.0.h,
        firstname: userProfile.firstName,
        imageUrl: userProfile.photoFileUri,
        onProfile: () => mainNotifier.onProfile(context),
      ),
      body: Builder(
        builder: (BuildContext context) {
          final asyncValues = [pendingActionAsync, docAsync, statAsync, commAsync];
          final anyIsLoading = asyncValues.any((e) => e.isLoading);
          final allHasValue = asyncValues.every((e) => e.hasValue);
          final anyHasError = asyncValues.any((e) => e.hasError);

          if (anyHasError && !anyIsLoading) {
            final asyncValue = asyncValues.firstWhere((e) {
              return e.error != null && e.stackTrace != null;
            });

            return NetworkErrorWidget(
              error: asyncValue.error!,
              stackTrace: asyncValue.stackTrace!,
              actionCallback: mainNotifier.refreshState,
            );
          }

          /// Show loading state only if any async value is still loading.
          /// But hide if loading and all the async have been previously
          /// loaded and all have values.
          /// Finally, if any is loading and all don't have values any at
          /// least one of the async has error, show the loading state.
          if (anyIsLoading && !allHasValue || anyHasError) {
            return const CustomerHomeLoadingShimmer();
          }

          final pendingAction = pendingActionAsync.value;
          final doc = docAsync.value;
          final stat = statAsync.value!;
          final feeds = commAsync.value!;

          return PaginatedScrollView(
            data: feeds.data,
            totalCount: feeds.totalCount,
            onFetch: commNotifier.onFetch,
            onRefresh: mainNotifier.refreshState,
            padding: EdgeInsets.fromLTRB(6.0.w, 0, 6.0.w, 24.0.h),
            slivers: <Widget>[
              SliverToBoxAdapter(child: 16.0.verticalSpace),

              // Pending action
              if (pendingAction != null)
                SliverPersistentHeader(
                  pinned: true,
                  delegate: StickyHeaderDelegate(
                    child: PendingActionBanner(
                      currentUserId: userProfile.id,
                      order: pendingAction,
                      onViewOrder: () =>
                          mainNotifier.onViewOrder(context, pendingAction),
                      onCancelOrder: () =>
                          mainNotifier.onCancelOrder(context, pendingAction.id),
                    ),
                  ),
                ),
              /// Announcement, MyOrders, MyEarnings, & MyActivities widget
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (doc != null)
                        AnnouncementContainer(
                          doc: doc,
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
              SliverPersistentHeader(
                pinned: true,
                delegate: StickyHeaderDelegate(
                  child: EarnByHelpingBanner(
                    onExplore: mainNotifier.onExplore,
                  ),
                ),
              ),
              SliverToBoxAdapter(child: 12.0.verticalSpace),

              /// Feeds empty state
              if (feeds.data.isEmpty)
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
                          'Find people’s post or create your own',
                          style: TextStyle(
                            fontWeight: FontWeight.normal,
                            fontSize: 14.0.spMin,
                          ),
                        ),
                        FilledButton(
                          onPressed: () => notifier.onPostFeed(context),
                          style: FilledButton.styleFrom(
                            backgroundColor: epicBlue,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: EdgeInsets.symmetric(horizontal: 40.0.w),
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
                              const Text('Post on your feed'),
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
              final details = feeds.data.elementAt(index);

              return ViewerTaskDetailsCard(
                taskDetails: details,
                onPressed: () => commNotifier.onPressed(context, details),
                onThreeDot: () =>
                    commNotifier.onMoreOption(context, details, false, false),
                onShare: () =>
                    commNotifier.onShare(context, details.id, details.title),
                onOfferHelp: () =>
                    commNotifier.onOfferHelp(context, details.id),
              );
            },
          );
        },
      ),
    );
  }
}
