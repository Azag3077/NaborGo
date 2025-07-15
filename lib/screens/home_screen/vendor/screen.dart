import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/network_error_widget.dart';
import '../../../components/scrollview.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/num.dart';
import '../../../pages/help_feed/community/provider.dart';
import '../../../pages/help_feed/components/card.dart';
import '../../../utils/providers.dart';
import '../components/app_bar.dart';
import '../components/loading_shimmer.dart';
import '../customer/components/categories.dart';
import '../customer/components/home_card.dart';
import '../customer/provider.dart';
import '../earn_by_helping_banner.dart';
import 'provider.dart';

class VendorHomeScreen extends ConsumerWidget {
  const VendorHomeScreen({super.key});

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;
    final vendorNotifier = ref.read(homeScreenNotifierProvider.notifier);
    final notifier = ref.read(customerHomeFutureProvider1);

    final postAsyncValue = ref.watch(communityTabProvider);
    final postNotifier = ref.read(communityTabProvider.notifier);

    return Scaffold(
      appBar: VendorHomeAppBar(
        firstname: userProfile.firstName,
        imageUrl: userProfile.photoFileUri,
        toolbarHeight: 72.0.h,
        onProfile: () => notifier.onProfile(context),
        onBellIcon: () => notifier.onBellIcon(context),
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
          return PaginatedScrollView(
            data: state.data,
            totalCount: state.totalCount,
            onFetch: postNotifier.onFetch,
            onRefresh: postNotifier.onRefresh,
            padding: EdgeInsets.fromLTRB(6.0.w, 0, 6.0.w, 24.0.h),
            slivers: <Widget>[
              _sliverHSpacer(12.0.h),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[

                      if (userProfile.isDocumentVerified == false)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: 8.0.w
                          ),
                          child: MaterialButton(
                            onPressed: () => vendorNotifier.onUpdateProfile(context),
                            elevation: 0,
                            highlightElevation: 0,
                            color: announcementBGColor,
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.0.w,
                              vertical: 8.0.h,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.0.r),
                            ),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        Work4MeText.announcement,
                                        style: Work4MeTextStyle.body2SemiBold,
                                      ),
                                      Text(
                                        Work4MeText.announcementSubText,
                                        style: Work4MeTextStyle.caption2Regular,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 8.0.w),
                                Container(
                                  padding: EdgeInsets.all(6.0.sp),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: epicBlue,
                                  ),
                                  child: Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                    size: 20.0.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      /// My Orders
                      Text(
                        'My Orders',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 18.0.spMin,
                        ),
                      ),
                      4.0.verticalSpace,
                      Row(
                        spacing: 10.0.w,
                        children: const <Widget>[
                          MyOrderCard(
                            label: 'Completed',
                            value: 68,
                            bgColor: Color(0xFFBFE4C2),
                            fgColor: Color(0xFF2C473D),
                          ),
                          MyOrderCard(
                            label: 'Ongoing',
                            value: 16,
                            bgColor: Color(0xFFB6CEF8),
                            fgColor: Color(0xFF3A5FEF),
                          ),
                          MyOrderCard(
                            label: 'Pending',
                            value: 10,
                            bgColor: Color(0xFFFDF5B9),
                            fgColor: Color(0xFF454748),
                          ),
                        ],
                      ),

                      14.0.verticalSpace,

                      /// My Earnings
                      Text(
                        'My Earnings',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 18.0.spMin,
                        ),
                      ),
                      4.0.verticalSpace,
                      Row(
                        spacing: 10.0.w,
                        children: const <Widget>[
                          MyEarningsCard(
                            label: 'This month',
                            price: 234567,
                          ),
                          MyEarningsCard(
                            label: 'This week',
                            price: 45000,
                          ),
                        ],
                      ),

                      14.0.verticalSpace,

                      /// Other vendors activities
                      Text(
                        'Other vendors activities',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 18.0.spMin,
                        ),
                      ),
                      4.0.verticalSpace,
                      Text(''),
                    ],
                  ),
                ),
              ),
              _getEarnByHelpingDivider(paddingTop: 12.h),
              _sliverHSpacer(5.0.h),
              SliverPersistentHeader(
                pinned: true,
                delegate: StickyHeaderDelegate(
                  child: EarnByHelpingBanner(
                    onExplore: notifier.onCommunity,
                  ),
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
              final details = state.data.elementAt(index);
              final isUserFeed = details.userId == userProfile.id;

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
                      postNotifier.onMoreOption(context, details, true),
                  onShare: () =>
                      postNotifier.onShare(context, details.id, details.title),
                );
              }

              return ViewerTaskDetailsCard(
                taskDetails: details,
                onPressed: () => postNotifier.onPressed(context, details),
                onThreeDot: () =>
                    postNotifier.onMoreOption(context, details, false),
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

class MyOrderCard extends StatelessWidget {
  const MyOrderCard({
    super.key,
    required this.label,
    required this.value,
    required this.bgColor,
    required this.fgColor,
  });

  final String label;
  final int value;
  final Color bgColor;
  final Color fgColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.0.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.0.r),
          color: bgColor,
        ),
        child: Column(
          children: <Widget>[
            Text(
              label,
              style: TextStyle(
                color: fgColor,
                fontSize: 14.0.spMin,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '$value',
              style: TextStyle(
                color: fgColor,
                fontSize: 20.0.spMin,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MyEarningsCard extends StatelessWidget {
  const MyEarningsCard({
    super.key,
    required this.label,
    required this.price,
  });

  final String label;
  final num price;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.0.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.0.r),
          color: Colors.grey.shade200.withValues(alpha: .8),
        ),
        child: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.0.spMin,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                price.toPrice(),
                style: TextStyle(
                  fontSize: 18.0.spMin,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
