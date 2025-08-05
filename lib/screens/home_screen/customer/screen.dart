import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../components/text_fields.dart';
import '../../../../constants/asset_path.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/text_constants.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../components/network_error_widget.dart';
import '../../../components/scrollview.dart';
import '../../../pages/help_feed/community/provider.dart';
import '../../../pages/help_feed/components/card.dart';
import '../../../utils/providers.dart';
import '../components/app_bar.dart';
import '../components/earn_by_helping_banner.dart';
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

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  @override
  Widget build(BuildContext context) {
    final userProfile = ref.watch(userProfileProvider);
    final mainNotifier = ref.read(customerHomePageProvider);

    final pendingActionAsync = ref.watch(customerPendingActionsProvider);
    final catAsync = ref.watch(homeServicesFutureProvider);
    final commAsync = ref.watch(communityTabProvider);

    final postNotifier = ref.read(communityTabProvider.notifier);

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
            borderColor: epicBlue,
            radius: 8.0.r,
            onTap: mainNotifier.onSearchService,
            margin: EdgeInsets.zero,
          ),
          8.0.verticalSpace,
        ],
      ),
      body: Builder(
        builder: (BuildContext context) {
          final asyncValues = [pendingActionAsync, catAsync, commAsync];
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
              actionCallback: () => mainNotifier.refreshState(true),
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
          final categories = catAsync.value!;
          final feeds = commAsync.value!;

          const limit = 8;
          final len = categories.services.length;
          final end = len == limit ? limit : min(limit - 1, len);
          final sublist = categories.services.sublist(0, end);
          final sublist1 = sublist.sublist(0, min(4, sublist.length));
          sublist.removeRange(0, min(4, sublist.length));

          final showMoreButton = len > limit;

          return PaginatedScrollView(
            data: feeds.data,
            totalCount: feeds.totalCount,
            onFetch: postNotifier.onFetch,
            onRefresh: mainNotifier.refreshState,
            padding: EdgeInsets.fromLTRB(6.0.w, 0, 6.0.w, 24.0.h),
            slivers: <Widget>[
              SliverToBoxAdapter(child: 12.0.verticalSpace),

              // Pending action
              if (pendingAction != null)
                SliverPersistentHeader(
                  pinned: true,
                  delegate: StickyHeaderDelegate(
                    child: PendingActionBanner(
                      currentUserId: userProfile!.id,
                      order: pendingAction,
                      onViewOrder: () =>
                          mainNotifier.onViewOrder(context, pendingAction),
                      onCancelOrder: () =>
                          mainNotifier.onCancelOrder(context, pendingAction.id),
                    ),
                  ),
                ),
              SwiperView(
                children: List.generate(3, (_) {
                  return Container(
                    padding: EdgeInsets.only(left: 18.0.w),
                    decoration: BoxDecoration(
                      color: epicBlue,
                      borderRadius: BorderRadius.circular(16.0.r),
                      image: const DecorationImage(
                        image: AssetImage(ImageAssetNames.cash),
                        alignment: Alignment.centerRight,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Earn',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                            color: Colors.white,
                            fontSize: 12.0.spMin,
                            height: 1,
                          ),
                        ),
                        Text(
                          'Extra cash with',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontFamily: r'Georama',
                            color: Colors.white,
                            fontSize: 16.0.spMin,
                            height: 1,
                          ),
                        ),
                        Image.asset(
                          Work4MeAssetsPath.logo,
                          height: 32.0.h,
                          color: Colors.white,
                        ),
                        Text(
                          'Work with people and earn extra',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            fontSize: 12.0.spMin,
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),

              /// Services and View more row
              SliverPersistentHeader(
                pinned: true,
                delegate: StickyHeaderDelegate(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 8.0.h),
                    child: InkWell(
                      onTap: mainNotifier.onMoreQuickRequest,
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
                pinned: true,
                delegate: StickyHeaderDelegate(
                  child: CategoriesGrid(
                    categories: sublist,
                    onCategory: (service) =>
                        mainNotifier.onQuickRequest(context, service),
                    onMore:
                        showMoreButton ? mainNotifier.onMoreQuickRequest : null,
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

              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.0.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.grey.shade200,
                        spreadRadius: 2.32,
                        blurRadius: 3,
                      ),
                    ],
                  ),
                  child: Row(
                    spacing: 8.0.w,
                    // children: <Widget>[
                    //   Expanded(
                    //     child: AppButton.plain(
                    //       text: 'Nearest',
                    //       backgroundColor: filterIndex == 0 ? epicBlue : null,
                    //       foregroundColor: filterIndex == 0 ? Colors.white : null,
                    //       onPressed: () => postNotifier.onFilterTabSwitch(0),
                    //     ),
                    //   ),
                    //   Expanded(
                    //     child: AppButton.plain(
                    //       text: 'Newest',
                    //       backgroundColor: filterIndex == 1 ? epicBlue : null,
                    //       foregroundColor: filterIndex == 1 ? Colors.white : null,
                    //       onPressed: () => postNotifier.onFilterTabSwitch(1),
                    //     ),
                    //   ),
                    // ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: 6.0.verticalSpace),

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
                          onPressed: () => mainNotifier.onPostFeed(context),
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
              final isUserFeed = details.userId == userProfile!.id;

              if (isUserFeed) {
                return OwnerTaskDetailsCard(
                  username: userProfile.fullName,
                  imageUrl: userProfile.photoFileUri,
                  title: details.title,
                  content: details.content,
                  createdOn: details.createdOn,
                  fileUris: details.fileUris,
                  onPressed: () => postNotifier.onPressed(context, details),
                  onThreeDot: () =>
                      postNotifier.onMoreOption(context, details, true, false),
                  onShare: () =>
                      postNotifier.onShare(context, details.id, details.title),
                );
              }

              return ViewerTaskDetailsCard(
                taskDetails: details,
                onPressed: () => postNotifier.onPressed(context, details),
                onThreeDot: () =>
                    postNotifier.onMoreOption(context, details, false, false),
                onShare: () =>
                    postNotifier.onShare(context, details.id, details.title),
                onOfferHelp: () =>
                    postNotifier.onOfferHelp(context, details.id),
              );
            },
          );
        },
      ),
    );
  }
}
