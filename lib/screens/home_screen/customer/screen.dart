import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../components/error_banner.dart';
import '../../../../components/text_fields.dart';
import '../../../../constants/asset_path.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/text_constants.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../components/network_error_widget.dart';
import '../../../components/scrollview.dart';
import '../../../core/services/ads_handler.dart';
import '../../../data/models/ad.dart';
import '../../../main.dart';
import '../../../pages/help_feed/community/provider.dart';
import '../../../pages/help_feed/components/card.dart';
import '../../../pages/post_and_regular_order_details/providers.dart';
import '../../../utils/providers.dart';
import '../ad_provider.dart';
import '../ad_skeleton.dart';
import '../components/app_bar.dart';
import '../components/loading_shimmer.dart';
import 'components/categories.dart';
import 'components/pending_action_banner.dart';
import 'components/sticky_header_delegate.dart';
import 'components/swiper.dart';
import 'provider.dart';

class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen>
    with RouteAware {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Invalidate to fetch fresh pending actions when screen mounts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(pendingActionsProvider);
    });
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
    routeObserver.unsubscribe(this);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didPopNext() {
    // When returning to this screen (e.g., after creating a post),
    // scroll to top to ensure all content is visible
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProfile = ref.watch(userProfileProvider);
    final mainNotifier = ref.read(customerHomePageProvider);

    final pendingActionAsync = ref.watch(pendingActionsProvider);
    final catAsync = ref.watch(homeServicesFutureProvider);
    final commAsync = ref.watch(communityTabProvider);

    final postNotifier = ref.read(communityTabProvider.notifier);
    final catNotifier = ref.read(homeServicesFutureProvider.notifier);
    final commNotifier = ref.read(communityTabProvider.notifier);

    // Check if there's an error but we have cached data
    final hasServicesErrorWithData =
        catAsync.hasValue && catNotifier.lastError != null;
    final hasCommErrorWithData =
        commAsync.hasValue && commNotifier.lastError != null;
    final hasAnyErrorWithData =
        hasServicesErrorWithData || hasCommErrorWithData;

    return Scaffold(
      appBar: CustomerHomeAppBar(
        toolbarHeight: 98.0.h,
        firstname: userProfile?.firstName,
        imageUrl: userProfile?.photoFileUri,
        onProfile: () => mainNotifier.onProfile(context),
        onBellIcon: () => mainNotifier.onBellIcon(context),
        extraChildren: <Widget>[
          CustomTextFormField(
            hintText: Work4MeText.searchService,
            prefixIcon: SvgPicture.asset(Work4MeSvgAssets.search),
            suffixIcon: SvgPicture.asset(Work4MeSvgAssets.filter),
            canRequestFocus: false,
            onTap: () => mainNotifier.onSearchService(context),
            margin: EdgeInsets.zero,
            radius: 12.0,
            borderColor: Colors.grey.shade300,
          ),
          8.0.verticalSpace,
        ],
      ),
      body: Builder(
        builder: (BuildContext context) {
          final asyncValues = [catAsync, commAsync];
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

            return Container(
              color: sectionColor,
              child: NetworkErrorWidget(
                error: asyncValue.error!,
                stackTrace: asyncValue.stackTrace!,
                actionCallback: () => mainNotifier.refreshState(true),
              ),
            );
          }

          // Keep showing cached pending action while refetching
          final cachedPendingAction = ref.watch(lastPendingActionProvider);
          final pendingAction = pendingActionAsync.when(
            data: (data) => data,
            loading: () => cachedPendingAction,
            error: (_, __) => cachedPendingAction,
          );

          final categories = catAsync.value!;
          final feeds = commAsync.value!;

          const int limit = 8;
          final int len = categories.services.length;
          final int end = len == limit ? limit : min(limit - 1, len);
          final sublist = categories.services.sublist(0, end);
          final sublist1 = sublist.sublist(0, min(4, sublist.length));
          sublist.removeRange(0, min(4, sublist.length));

          final bool showMoreButton = len > limit;

          return Column(
            children: <Widget>[
              // ====== ERROR BANNER (if cached data exists) ======
              if (hasAnyErrorWithData)
                ErrorBanner(
                  message: getErrorMessage(
                      catNotifier.lastError ?? commNotifier.lastError),
                ),

              Expanded(
                child: PaginatedScrollView(
                  controller: _scrollController,
                  data: feeds.data,
                  totalCount: feeds.totalCount,
                  onFetch: postNotifier.onFetch,
                  onRefresh: mainNotifier.refreshState,
                  padding: EdgeInsets.fromLTRB(6.0.w, 0, 6.0.w, 80.0.h),
                  slivers: <Widget>[
                    // ====== SECTION BAND (pending action on sectionColor) ======
                    if (pendingAction != null && pendingAction.id.isNotEmpty)
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: StickyHeaderDelegate(
                          child: Container(
                            color: sectionColor, // paint ONLY this band
                            child: PendingActionBanner(
                              currentUserId: userProfile!.id,
                              order: pendingAction,
                              activeOrderId:
                                  ref.watch(activeOrderDetailsIdProvider),
                              onViewOrder: () => mainNotifier.onViewOrder(
                                  context, pendingAction),
                              onCancelOrder: () => mainNotifier.onCancelOrder(
                                  context, pendingAction.id),
                              onRequestNewVendor: () =>
                                  mainNotifier.onSearchService(context),
                              onDismiss: () => mainNotifier
                                  .onDismissCompletedOrder(pendingAction.id),
                            ),
                          ),
                        ),
                      ),
                    // ====== ADVERT (SwiperView) — gutters colored inside SwiperView ======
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

                          return SwiperView(
                            children: children,
                            backgroundColor:
                                pendingAction != null ? sectionColor : null,
                          );
                        },
                      );
                    }()),
                    if (pendingAction != null && pendingAction.id.isNotEmpty)
                      SliverToBoxAdapter(
                        child: ColoredBox(
                          color: sectionColor,
                          child: SizedBox(height: 12.0.h),
                        ),
                      ),

                    // ====== From here down: unaffected (no band color) ======

                    /// Services and View more row
                    SliverPersistentHeader(
                      pinned: pendingAction == null,
                      delegate: StickyHeaderDelegate(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                              16.0.w,
                              pendingAction == null ? 8.0.h : 16.0.h,
                              16.0.w,
                              8.0.h),
                          child: InkWell(
                            onTap: () =>
                                mainNotifier.onMoreQuickRequest(context),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text('Services',
                                    style: Work4MeTextStyle.body2SemiBold),
                                Text(
                                  'View more',
                                  style: TextStyle(
                                    color: epicBlue,
                                    fontSize: 12.0.spMin,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(child: 8.0.verticalSpace),

                    /// First 4 categories
                    SliverToBoxAdapter(
                      child: CategoriesGrid(
                        categories: sublist1,
                        onCategory: (service) =>
                            mainNotifier.onQuickRequest(context, service),
                      ),
                    ),
                    SliverToBoxAdapter(child: 8.0.verticalSpace),

                    /// Remaining categories
                    SliverPersistentHeader(
                      pinned: pendingAction == null,
                      delegate: StickyHeaderDelegate(
                        child: CategoriesGrid(
                          categories: sublist,
                          onCategory: (service) =>
                              mainNotifier.onQuickRequest(context, service),
                          onMore: showMoreButton
                              ? () => mainNotifier.onMoreQuickRequest(context)
                              : null,
                        ),
                      ),
                    ),

                    /// Earn by helping widget with neighbor posts label
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: StickyHeaderDelegate(
                        child: Column(
                          children: [
                            if (feeds.data.isNotEmpty) ...[
                              8.verticalSpace,
                              Container(
                                color: Colors.white,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16.w, vertical: 6.h),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Divider(
                                        thickness: 0.8,
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 12.w),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.people_outline_rounded,
                                            size: 14.sp,
                                            color: Colors.grey.shade500,
                                          ),
                                          6.horizontalSpace,
                                          Text(
                                            'See how you can help your neighbors',
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(
                                        thickness: 0.8,
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            Container(
                              margin: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h),
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE3F1FF),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(8.r),
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(8.r)),
                                    child: Icon(
                                      Icons.volunteer_activism,
                                      color: epicBlue,
                                    ),
                                  ),
                                  12.horizontalSpace,
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text('Earn by helping',
                                            style:
                                                Work4MeTextStyle.body2SemiBold),
                                        2.verticalSpace,
                                        Text('Answer community requests',
                                            style: Work4MeTextStyle
                                                .caption2Regular),
                                      ],
                                    ),
                                  ),
                                  8.horizontalSpace,
                                  InkWell(
                                    onTap: mainNotifier.onExplore,
                                    borderRadius: BorderRadius.circular(8.r),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                        vertical: 6.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: epicBlue,
                                        borderRadius:
                                            BorderRadius.circular(8.r),
                                      ),
                                      child: Text(
                                        'Explore>',
                                        style: Work4MeTextStyle.caption2Regular
                                            .copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Divider(
                              thickness: 1.2.h,
                              height: 1.0,
                              endIndent: 16.w,
                              indent: 16.w,
                              color: const Color(0xFFE0E0E0),
                            ),
                            3.verticalSpace,
                          ],
                        ),
                      ),
                    ),

                    if (feeds.data.isEmpty)
                      SliverToBoxAdapter(
                        child: Center(
                          child: Column(
                            spacing: 8.0.h,
                            children: <Widget>[
                              24.verticalSpace,
                              Image.asset(ImageAssetNames.emptyFeed),
                              Text(
                                'No neighbor posts yet',
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 17.0.spMin,
                                ),
                              ),
                              Text(
                                'Be the first to share with your neighbors',
                                style: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  fontSize: 14.0.spMin,
                                ),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    mainNotifier.onPostFeed(context),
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
                                    const Text('Share with Neighbors'),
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
                    final isUserFeed = details.userId == userProfile!.id;

                    if (isUserFeed) {
                      return OwnerTaskDetailsCard(
                        username: userProfile.fullName,
                        imageUrl: userProfile.photoFileUri,
                        title: details.title,
                        content: details.content,
                        createdOn: details.createdOn,
                        fileUris: details.fileUris,
                        onPressed: () =>
                            postNotifier.onPressed(context, details),
                        onThreeDot: () => postNotifier.onMoreOption(
                            context, details, true, false),
                        onShare: () => postNotifier.onShare(
                            context, details.id, details.title),
                      );
                    }

                    return ViewerTaskDetailsCard(
                      taskDetails: details,
                      onPressed: () => postNotifier.onPressed(context, details),
                      onThreeDot: () => postNotifier.onMoreOption(
                          context, details, false, false),
                      onShare: () => postNotifier.onShare(
                          context, details.id, details.title),
                      onOfferHelp: () =>
                          postNotifier.onOfferHelp(context, details.id),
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
