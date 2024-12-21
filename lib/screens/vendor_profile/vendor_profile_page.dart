import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../components/error_widget.dart';
import '../../components/place_holders.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../core/extensions/num.dart';
import '../../data/models/vendor_service.dart';
import 'components/about_me_tab.dart';
import 'components/media_tab.dart';
import 'components/reviews_tab.dart';
import 'providers/vendor_profile_provider.dart';

class VendorProfileScreen extends ConsumerWidget {
  const VendorProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ModalRoute.of(context)!.settings.arguments as VendorService;
    final id = service.id;
    final averageRating = service.rating;
    final reviewCount = service.totalReviewCount;

    final stateAsyncValue = ref.watch(vendorProfileFutureNotifierProvider(id));
    final notifier = ref.read(vendorProfileFutureNotifierProvider(id).notifier);

    return Scaffold(
      body: stateAsyncValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) {
          return FutureErrorWidget(
            error: error,
            stackTrace: stackTrace,
            actionCallback: () =>
                ref.invalidate(vendorProfileFutureNotifierProvider),
          );
        },
        data: (service) {
          return Column(
            children: <Widget>[
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  // onNotification: notifier.onNotification,
                  onNotification: (_) => true,
                  child: RefreshIndicator.adaptive(
                    // onRefresh: notifier.onRefresh,
                    onRefresh: () async => {},
                    child: CustomScrollView(
                      slivers: <Widget>[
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
                            padding: EdgeInsets.all(16.0.sp),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Column(
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            service.vendor.user.fullname,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: Work4MeTextStyle
                                                .body2SemiBold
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
                                            Text(
                                              '$averageRating '
                                              '(${reviewCount.delimitate()} '
                                              'review${reviewCount > 1 ? 's' : ''})',
                                              style: Work4MeTextStyle
                                                  .body2SemiBold
                                                  .copyWith(
                                                fontSize: 13.sp,
                                              ),
                                            )
                                          ],
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8.0.h),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: <Widget>[
                                        Row(
                                          children: <Widget>[
                                            Text(
                                              Work4MeText.startsFrom,
                                              style: Work4MeTextStyle
                                                  .caption2Medium,
                                            ),
                                            SizedBox(width: 4.0.w),
                                            Text(
                                              12340.toPrice(),
                                              style: Work4MeTextStyle
                                                  .caption2Regular
                                                  .copyWith(
                                                color: epicBlue,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8.0.w,
                                            vertical: 2.0.h,
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(4.0),
                                            color: greenColorPrimary,
                                          ),
                                          child: Text(
                                            Work4MeText.available,
                                            style: Work4MeTextStyle
                                                .caption2Regular
                                                .copyWith(
                                              color: greenColor1,
                                              fontSize: 10.sp,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                AboutMeTab(service.description),
                                if (service.medias.isNotEmpty)
                                  MediaTab(service.medias),
                              ],
                            ),
                          ),
                        ),
                        ReviewsTab(id),
                      ],
                    ),
                  ),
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
          );
        },
      ),
    );
  }
}
