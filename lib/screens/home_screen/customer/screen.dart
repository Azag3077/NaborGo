import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../components/error_widget.dart';
import '../../../../components/text_fields.dart';
import '../../../../constants/asset_path.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/text_constants.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../../routers/app_routes.dart';
import '../../../pages/help_feed/components/list_tile.dart';
import '../../../pages/help_feed/page.dart';
import '../../../pages/help_feed/provider.dart';
import '../components/app_bar.dart';
import '../components/loading_shimmer.dart';
import 'components/categories.dart';
import 'components/swiper.dart';
import 'provider.dart';

class CustomerHomeScreen extends ConsumerWidget with RouteAware {
  const CustomerHomeScreen({super.key});

  SliverToBoxAdapter _sliverHSpacer([double? height]) {
    return SliverToBoxAdapter(child: SizedBox(height: height ?? 16.0.h));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catsAsyncValue = ref.watch(customerHomeFutureProvider);
    final postAsyncValue = ref.watch(helpFeedPageProvider(null));

    final notifier = ref.read(customerHomeFutureProvider.notifier);

    final isLoading = catsAsyncValue.isLoading || postAsyncValue.isLoading;
    final hasError = catsAsyncValue.hasError || postAsyncValue.hasError;
    final error = catsAsyncValue.error ?? postAsyncValue.error;
    final stackTrace = catsAsyncValue.stackTrace ?? postAsyncValue.stackTrace;
    final posts = postAsyncValue.value ?? [];

    return Scaffold(
      appBar: HomeAppBar(
        toolbarHeight: 132.0.h,
        onBellIcon: () => notifier.onBellIcon(context),
        extraChildren: <Widget>[
          SizedBox(height: 10.0.h),
          CustomTextField(
            hintText: Work4MeText.searchService,
            prefixIcon: SvgPicture.asset(Work4MeSvgAssets.search),
            suffixIcon: SvgPicture.asset(Work4MeSvgAssets.filter),
            canRequestFocus: false,
            borderColor: epicBlue,
            radius: 8.0.r,
            onTap: () => pushNamed(context, AppRoutes.search.routeName),
          ),
          SizedBox(height: 18.0.h),
        ],
      ),
      body: isLoading
          ? const CustomerHomeLoadingShimmer()
          : hasError
              ? FutureErrorWidget(
                  error: error!,
                  stackTrace: stackTrace!,
                  actionCallback: notifier.retry,
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    var _ =
                        await ref.refresh(customerHomeFutureProvider.future);
                    return await ref.refresh(helpFeedPageProvider(null));
                  },
                  child: CustomScrollView(
                    slivers: <Widget>[
                      _sliverHSpacer(),
                      SwiperView(
                        children: List.generate(3, (_) {
                          return Container(
                            padding: EdgeInsets.only(left: 24.0.w),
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
                                    color: Colors.white,
                                    fontSize: 12.0.sp,
                                    height: 1,
                                  ),
                                ),
                                Text(
                                  'Extra cash with',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    fontSize: 16.0.sp,
                                    height: 1,
                                  ),
                                ),
                                Text(
                                  'Work For Me',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontSize: 23.51.sp,
                                    height: 1,
                                  ),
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
                      _sliverHSpacer(),
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: StickyHeaderDelegate(
                          child: const CategoriesView(),
                          childHeight: 290.0.h,
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding:
                              EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.h, 0),
                          child: InkWell(
                            onTap: () =>
                                pushNamed(context, HelpFeedPage.routeName),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  'Help feed',
                                  style: Work4MeTextStyle.body2SemiBold,
                                ),
                                Text(
                                  'Community',
                                  style: TextStyle(
                                    color: epicBlue,
                                    fontSize: 12.0.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (posts.isEmpty)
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
                                  onPressed: notifier.onPostFeed,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: epicBlue,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 40.0.w),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(8.0.r),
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
                      else
                        SliverPadding(
                          padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final post = posts.elementAt(index);

                                return HelpFeedListTile(
                                  post: post,
                                  onTap: () {},
                                );
                              },
                              childCount: posts.length,
                            ),
                          ),
                        ),
                      _sliverHSpacer(24.0.h),
                    ],
                  ),
                ),
      // body: stateAsyncValue.when(
      //   loading: () => const CustomerHomeLoadingShimmer(),
      //   error: (Object error, StackTrace stackTrace) {
      //     return FutureErrorWidget(
      //       error: error,
      //       stackTrace: stackTrace,
      //       actionCallback: notifier.retry,
      //     );
      //   },
      //   data: (state) {
      //     return RefreshIndicator(
      //       onRefresh: () async => ref.refresh(customerHomeFutureProvider),
      //       child: CustomScrollView(
      //         slivers: <Widget>[
      //           _sliverHSpacer(),
      //           SwiperView(
      //             children: List.generate(3, (_) {
      //               return Container(
      //                 padding: EdgeInsets.only(left: 24.0.w),
      //                 decoration: BoxDecoration(
      //                   color: epicBlue,
      //                   borderRadius: BorderRadius.circular(16.0.r),
      //                   image: const DecorationImage(
      //                     image: AssetImage(ImageAssetNames.cash),
      //                     alignment: Alignment.centerRight,
      //                   ),
      //                 ),
      //                 child: Column(
      //                   mainAxisAlignment: MainAxisAlignment.center,
      //                   crossAxisAlignment: CrossAxisAlignment.start,
      //                   children: <Widget>[
      //                     Text(
      //                       'Earn',
      //                       style: TextStyle(
      //                         fontWeight: FontWeight.w600,
      //                         color: Colors.white,
      //                         fontSize: 12.0.sp,
      //                         height: 1,
      //                       ),
      //                     ),
      //                     Text(
      //                       'Extra cash with',
      //                       style: TextStyle(
      //                         fontWeight: FontWeight.w700,
      //                         color: Colors.white,
      //                         fontSize: 16.0.sp,
      //                         height: 1,
      //                       ),
      //                     ),
      //                     Text(
      //                       'Work For Me',
      //                       style: TextStyle(
      //                         fontWeight: FontWeight.bold,
      //                         color: Colors.white,
      //                         fontSize: 23.51.sp,
      //                         height: 1,
      //                       ),
      //                     ),
      //                     Text(
      //                       'Work with people and earn extra',
      //                       style: TextStyle(
      //                         fontWeight: FontWeight.w500,
      //                         color: Colors.white,
      //                         fontSize: 12.0.sp,
      //                         height: 1,
      //                       ),
      //                     ),
      //                   ],
      //                 ),
      //               );
      //             }),
      //           ),
      //           _sliverHSpacer(),
      //           SliverPersistentHeader(
      //             pinned: true,
      //             delegate: StickyHeaderDelegate(
      //               child: const CategoriesView(),
      //               childHeight: 290.0.h,
      //             ),
      //           ),
      //           SliverToBoxAdapter(
      //             child: Padding(
      //               padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.h, 0),
      //               child: InkWell(
      //                 onTap: () => pushNamed(context, HelpFeedPage.routeName),
      //                 child: Row(
      //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //                   children: <Widget>[
      //                     Text(
      //                       'Help feed',
      //                       style: Work4MeTextStyle.body2SemiBold,
      //                     ),
      //                     Text(
      //                       'Community',
      //                       style: TextStyle(
      //                         color: epicBlue,
      //                         fontSize: 12.0.sp,
      //                       ),
      //                     ),
      //                   ],
      //                 ),
      //               ),
      //             ),
      //           ),
      //           SliverPadding(
      //             padding: EdgeInsets.symmetric(horizontal: 16.0.w),
      //             sliver: SliverList(
      //               delegate: SliverChildBuilderDelegate(
      //                 (context, index) {
      //                   const post = Post(
      //                     id: 1,
      //                     title: 'Who has a ladder?',
      //                     content: 'I need it to fix my roof tomorrow.',
      //                     customerName: 'Seth Rollins',
      //                     customerPhotoFileUri: Work4MeAssetsPath.profile,
      //                     distanceAwayInMetres: 123,
      //                     fileUri: 'fileUri',
      //                   );
      //
      //                   return HelpFeedListTile(
      //                     post: post,
      //                     onTap: () {},
      //                   );
      //                 },
      //                 childCount: 10,
      //               ),
      //             ),
      //           ),
      //           _sliverHSpacer(24.0.h),
      //         ],
      //       ),
      //     );
      //   },
      // ),
    );
  }
}
