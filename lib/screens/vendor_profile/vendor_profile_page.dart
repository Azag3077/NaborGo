import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../components/error_widget.dart';
import '../../components/place_holders.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../services/models/vendor_profile.dart';
import 'components/about_me_tab.dart';
import 'components/media_tab.dart';
import 'components/reviews_tab.dart';
import 'vendor_profile_provider.dart';

class VendorProfileScreen extends ConsumerWidget {
  const VendorProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ModalRoute.of(context)!.settings.arguments as String;
    final stateAsyncValue = ref.watch(vendorProfileFutureNotifierProvider(id));
    final notifier = ref.read(vendorProfileFutureNotifierProvider(id).notifier);

    return stateAsyncValue.when(
      skipLoadingOnRefresh: false,
      loading: () => const Material(
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (Object error, StackTrace stackTrace) {
        return Material(
          child: FutureErrorWidget(
            error: error,
            stackTrace: stackTrace,
            actionCallback: () =>
                ref.invalidate(vendorProfileFutureNotifierProvider),
          ),
        );
      },
      data: (service) {
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            body: NestedScrollView(
              headerSliverBuilder: (BuildContext context, _) {
                return <Widget>[
                  // SliverAppBar for the image and scrolling header
                  SliverAppBar(
                    pinned: true,
                    expandedHeight: 220.0.h,
                    title: const Text(Work4MeText.profile),
                    flexibleSpace: FlexibleSpaceBar(
                      background: GestureDetector(
                        onTap: () => notifier.onTapImage(
                            context, service.vendor.user.photoFileUri),
                        child: Hero(
                          tag: service.vendor.user.photoFileUri,
                          child: ImageLoader(
                            service.vendor.user.photoFileUri,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Sliver for the user text and icons
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(12.0.sp),
                      child: Column(
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  service.vendor.user.fullname,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Work4MeTextStyle.body2SemiBold
                                      .copyWith(height: 1.2),
                                ),
                              ),
                              SizedBox(width: 4.0.w),
                              Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.star,
                                    color: Colors.amber,
                                    size: 18.0.sp,
                                  ),
                                  SizedBox(width: 6.0.w),
                                  // Text(
                                  //   '${service.averageRating} '
                                  //   '(${service.reviewCount.delimitate()} '
                                  //   'review${service.reviewCount > 1 ? 's' : ''})',
                                  //   style: Work4MeTextStyle.body2SemiBold.copyWith(
                                  //     fontSize: 13.sp,
                                  //   ),
                                  // )
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 8.0.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Text(
                                    Work4MeText.startsFrom,
                                    style: Work4MeTextStyle.caption2Medium,
                                  ),
                                  SizedBox(width: 4.0.w),
                                  // Text(
                                  //   service.price.toPrice(),
                                  //   style: Work4MeTextStyle.caption2Regular.copyWith(
                                  //     color: epicBlue,
                                  //     fontWeight: FontWeight.bold,
                                  //   ),
                                  // ),
                                ],
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.0.w,
                                  vertical: 2.0.h,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4.0),
                                  color: greenColorPrimary,
                                ),
                                child: Text(
                                  Work4MeText.available,
                                  style:
                                      Work4MeTextStyle.caption2Regular.copyWith(
                                    color: greenColor1,
                                    fontSize: 10.sp,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // SliverPersistentHeader for the TabBar
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _TabBarDelegate(
                      TabBar(
                        labelColor: epicBlue,
                        indicatorColor: epicBlue,
                        unselectedLabelColor: unselectedLabelColor,
                        labelStyle: Work4MeTextStyle.caption2Medium
                            .copyWith(fontSize: 14.sp),
                        tabs: const <Tab>[
                          Tab(text: Work4MeText.aboutMe),
                          Tab(text: Work4MeText.media),
                          Tab(text: Work4MeText.reviews),
                        ],
                      ),
                    ),
                  ),
                ];
              },
              body: Column(
                children: <Widget>[
                  Expanded(
                    child: TabBarView(
                      children: <Widget>[
                        const AboutMeTab(''),
                        MediaTab(service.medias),
                        ReviewsTab(id),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.all(16.0.sp),
                    decoration: BoxDecoration(
                      color: whiteText,
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: borderColor,
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: CustomOutlinedButton(
                      text: Work4MeText.request,
                      onPressed: () => notifier.onRequest(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(title: const Text(Work4MeText.profile)),
            resizeToAvoidBottomInset: false,
            body: Column(
              children: <Widget>[
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0.sp),
                    child: Column(
                      children: <Widget>[
                        _buildProfileInfoLayout(
                          service: service,
                          onTap: () => notifier.onTapImage(
                              context, service.vendor.user.photoFileUri),
                        ),
                        SizedBox(height: 8.0.h),
                        TabBar(
                          labelColor: epicBlue,
                          indicatorColor: epicBlue,
                          unselectedLabelColor: unselectedLabelColor,
                          labelStyle: Work4MeTextStyle.caption2Medium
                              .copyWith(fontSize: 14.sp),
                          tabs: const <Tab>[
                            Tab(text: Work4MeText.aboutMe),
                            Tab(text: Work4MeText.media),
                            Tab(text: Work4MeText.reviews),
                          ],
                        ),
                        SizedBox(height: 8.0.h),
                        const Expanded(
                          child: TabBarView(
                            children: <Widget>[
                              // AboutMeTab(about: service.about),
                              AboutMeTab(''),
                              MediaTab([]),
                              // ReviewsTab(reviews: service.reviews),
                              ReviewsTab(''),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // The base button
                Container(
                  padding: EdgeInsets.all(16.0.sp),
                  decoration: BoxDecoration(
                    color: whiteText,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: borderColor,
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: CustomOutlinedButton(
                    text: Work4MeText.request,
                    onPressed: () => notifier.onRequest(context),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileInfoLayout({
    required VendorProfile service,
    required VoidCallback onTap,
  }) {
    return ColoredBox(
      color: cardColor,
      child: Column(
        children: <Widget>[
          GestureDetector(
            onTap: onTap,
            child: Hero(
              tag: service.vendor.user.photoFileUri,
              child: ImageLoader(
                service.vendor.user.photoFileUri,
                width: double.infinity,
                height: 198.0.h,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(12.0.sp),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        service.vendor.user.fullname,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Work4MeTextStyle.body2SemiBold
                            .copyWith(height: 1.2),
                      ),
                    ),
                    SizedBox(width: 4.0.w),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: 18.0.sp,
                        ),
                        SizedBox(width: 6.0.w),
                        // Text(
                        //   '${service.averageRating} '
                        //   '(${service.reviewCount.delimitate()} '
                        //   'review${service.reviewCount > 1 ? 's' : ''})',
                        //   style: Work4MeTextStyle.body2SemiBold.copyWith(
                        //     fontSize: 13.sp,
                        //   ),
                        // )
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 8.0.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          Work4MeText.startsFrom,
                          style: Work4MeTextStyle.caption2Medium,
                        ),
                        SizedBox(width: 4.0.w),
                        // Text(
                        //   service.price.toPrice(),
                        //   style: Work4MeTextStyle.caption2Regular.copyWith(
                        //     color: epicBlue,
                        //     fontWeight: FontWeight.bold,
                        //   ),
                        // ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.0.w,
                        vertical: 2.0.h,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4.0),
                        color: greenColorPrimary,
                      ),
                      child: Text(
                        Work4MeText.available,
                        style: Work4MeTextStyle.caption2Regular.copyWith(
                          color: greenColor1,
                          fontSize: 10.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Custom SliverPersistentHeaderDelegate for TabBar
class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _TabBarDelegate(this.tabBar);

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: tabBar,
    );
  }

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}
