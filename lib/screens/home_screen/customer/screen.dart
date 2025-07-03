import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/network_error_widget.dart';
import '../../../../components/text_fields.dart';
import '../../../../constants/asset_path.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/text_constants.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../components/scrollview.dart';
import '../../../data/models/order_pending_action.dart';
import '../../../pages/help_feed/components/card.dart';
import '../../../pages/help_feed/community/provider.dart';
import '../../../utils/providers.dart';
import '../components/app_bar.dart';
import '../components/loading_shimmer.dart';
import 'components/categories.dart';
import 'components/home_card.dart';
import 'components/pending_action_banner.dart';
import 'components/swiper.dart';
import 'provider.dart';

class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen>
    with AutomaticKeepAliveClientMixin {
  SliverToBoxAdapter _sliverHSpacer([double? height]) {
    return SliverToBoxAdapter(child: SizedBox(height: height ?? 16.0.h));
  }

  SliverPersistentHeader _getEarnByHelpingDivider(
      {double? paddingTop, double? paddingBottom}) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: StickyHeaderDelegate(
        child: Padding(
          padding:
              EdgeInsets.only(top: paddingTop ?? 0, bottom: paddingBottom ?? 0),
          child: Divider(
            thickness: 1.2.h,
            height: 1.0,
            endIndent: 16.w,
            indent: 16.w,
            color: const Color(0xFFE0E0E0),
          ),
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildClickableTitle(
      {String? icon,
      required String titleText,
      required String buttonText,
      required VoidCallback onTap,
      double? paddingTop,
      double? paddingBottom,
      double? paddingLeft,
      double? paddingRight}) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            paddingLeft ?? 16.0.w,
            paddingTop ?? 16.0.h,
            paddingRight ?? 16.0.w,
            paddingBottom ?? 8.0.h),
        child: InkWell(
          onTap: onTap,
          child: Row(
            children: <Widget>[
              if (icon != null) ...[
                Image.asset(icon, height: 24.0.sp),
                4.horizontalSpace,
              ],
              Text(
                titleText,
                style: Work4MeTextStyle.body2SemiBold,
              ),
              const Spacer(),
              Text(
                buttonText,
                style: TextStyle(
                  color: epicBlue,
                  fontSize: 12.0.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required to make keepAlive work

    final userProfile = ref.watch(userProfileProvider);
    final catAsyncValue = ref.watch(customerHomeFutureProvider);
    final notifier = ref.read(customerHomeFutureProvider1);
    final categories = catAsyncValue.valueOrNull;

    final postAsyncValue = ref.watch(communityTabProvider);
    final postNotifier = ref.read(communityTabProvider.notifier);

    bool isAuthenticated() {
      return userProfile != null && !userProfile.isGuest;
    }

    AsyncValue<OrderPendingAction?> pendingActionAsyncValue =
        const AsyncValue.data(null);

    if (isAuthenticated()) {
      pendingActionAsyncValue = ref.watch(customerPendingActionsProvider);
    }

    return Scaffold(
      appBar: HomeAppBar(
        toolbarHeight: 98.0.h,
        firstname: userProfile?.firstName,
        imageUrl: userProfile?.photoFileUri,
        onProfile: () => notifier.onProfile(context),
        onBellIcon: () => notifier.onBellIcon(context),
        extraChildren: <Widget>[
          CustomTextField(
            hintText: Work4MeText.searchService,
            prefixIcon: SvgPicture.asset(Work4MeSvgAssets.search),
            suffixIcon: SvgPicture.asset(Work4MeSvgAssets.filter),
            canRequestFocus: false,
            borderColor: epicBlue,
            radius: 8.0.r,
            onTap: notifier.onSearchService,
          ),
        ],
      ),
      body: postAsyncValue.when(
        loading: () => const CustomerHomeLoadingShimmer(),
        error: (error, stackTrace) {
          return NetworkErrorWidget(
            error: error,
            stackTrace: stackTrace,
            actionCallback: notifier.onRetry,
          );
        },
        data: (state) {
          const limit = 8;
          final len = categories?.services.length ?? 0;
          final end = len == limit ? limit : min(limit - 1, len);
          final sublist = categories?.services.sublist(0, end) ?? [];
          final sublist1 = sublist.sublist(0, min(4, sublist.length));
          sublist.removeRange(0, min(4, sublist.length));

          final showMoreButton = len > limit;

          return PaginatedScrollView(
            data: state.data,
            totalCount: state.totalCount,
            onFetch: postNotifier.onFetch,
            onRefresh: postNotifier.onRefresh,
            padding: EdgeInsets.fromLTRB(6.0.w, 0, 6.0.w, 24.0.h),
            slivers: <Widget>[
              _sliverHSpacer(4.0.h),

              // Pending action
              if (isAuthenticated())
                pendingActionAsyncValue.when(
                  data: (order) {
                    if (order == null) {
                      return const SliverToBoxAdapter(child: SizedBox.shrink());
                    }

                    return PendingActionBanner(
                      order: order,
                      onViewOrder: () => notifier.onViewOrder(context, order),
                    );
                  },
                  loading: () => const SliverToBoxAdapter(),
                  error: (e, st) => const SliverToBoxAdapter(),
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
                            fontSize: 12.0.sp,
                            height: 1,
                          ),
                        ),
                        Text(
                          'Extra cash with',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontFamily: r'Georama',
                            color: Colors.white,
                            fontSize: 16.0.sp,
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
                            fontSize: 12.0.sp,
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),

              SliverPersistentHeader(
                pinned: true,
                delegate: StickyHeaderDelegate(
                  child: _buildClickableTitle(
                    titleText: 'Services',
                    buttonText: 'View more',
                    onTap: notifier.onMoreQuickRequest,
                  ).child!,
                ),
              ),
              _sliverHSpacer(8.0.h),

              // First 4 categories
              SliverToBoxAdapter(
                child: GridView(
                  shrinkWrap: true,
                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 40.0.w,
                    mainAxisSpacing: 8.0.h,
                    childAspectRatio: 0.7,
                  ),
                  children: sublist1.map(
                    (service) {
                      return QuickRequestCard(
                        key: ValueKey<int>(service.id),
                        id: service.id,
                        iconUrl: service.iconUrl,
                        color: service.iconBgColor,
                        text: service.name,
                        onPressed: () =>
                            notifier.onQuickRequest(context, service),
                      );
                    },
                  ).toList(),
                ),
              ),

              _sliverHSpacer(8.0.h),

              // Remaining categories
              SliverPersistentHeader(
                pinned: true,
                delegate: StickyHeaderDelegate(
                  child: GridView(
                    shrinkWrap: true,
                    padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 40.0.w,
                      mainAxisSpacing: 8.0.h,
                      childAspectRatio: 0.7,
                    ),
                    children: <Widget>[
                      ...sublist.map(
                        (service) {
                          return QuickRequestCard(
                            key: ValueKey<int>(service.id),
                            id: service.id,
                            iconUrl: service.iconUrl,
                            color: service.iconBgColor,
                            text: service.name,
                            onPressed: () =>
                                notifier.onQuickRequest(context, service),
                          );
                        },
                      ),
                      if (showMoreButton)
                        QuickRequestCard(
                          key: const ValueKey<int>(-1),
                          iconUrl: Work4MeSvgAssets.more,
                          color: serviceColor8,
                          text: Work4MeText.service8,
                          onPressed: notifier.onMoreQuickRequest,
                        ),
                    ],
                  ),
                ),
              ),

              _getEarnByHelpingDivider(paddingTop: 12.h),

              _sliverHSpacer(5.0.h),
              SliverPersistentHeader(
                pinned: true,
                delegate: StickyHeaderDelegate(
                  child: _buildClickableTitle(
                    paddingTop: 1.0.h,
                    paddingBottom: 1.0.h,
                    icon: ImageAssetNames.dollar,
                    titleText: 'Earn by helping',
                    buttonText: 'Community',
                    onTap: notifier.onCommunity,
                  ).child!,
                ),
              ),
              _sliverHSpacer(5.0.h),
              _getEarnByHelpingDivider(paddingBottom: 0.h),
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
              _sliverHSpacer(12.0.h),
              if (state.data.isEmpty)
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
                            fontSize: 17.0.sp,
                          ),
                        ),
                        Text(
                          'Find people’s post or create your own',
                          style: TextStyle(
                            fontWeight: FontWeight.normal,
                            fontSize: 14.0.sp,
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
              final details = state.data.elementAt(index);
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
                  onThreeDot: () => postNotifier.onMoreOption(context, details, true),
                  onShare: () =>
                      postNotifier.onShare(context, details.id, details.title),
                );
              }

              return ViewerTaskDetailsCard(
                taskDetails: details,
                onPressed: () => postNotifier.onPressed(context, details),
                onThreeDot: () => postNotifier.onMoreOption(context, details, false),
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
