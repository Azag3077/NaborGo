import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/network_error_widget.dart';
import '../../components/scrollview.dart';
import '../../constants/color_constants.dart';
import '../../data/models/offer.dart';
import '../../routers/router.dart';
import '../../screens/chat/components/profile_image.dart';
import '../../screens/home_screen/customer/components/home_card.dart';
import '../../screens/image_viewer/page.dart';
import '../vendor_profile/components/review_view.dart';
import 'provider.dart';

class HelperProfilePreviewPage extends ConsumerWidget {
  const HelperProfilePreviewPage(this.profile, {super.key});

  final InterestedHelper profile;

  static const String routeName = 'helper-profile-preview';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = helperProfileReviewProvider(profile.userId);
    final notifier = ref.watch(provider.notifier);
    final async = ref.watch(provider);
    final reviewData = async.valueOrNull;

    return Scaffold(
      body: SafeArea(
        child: PaginatedScrollView(
          data: reviewData?.data ?? [],
          totalCount: reviewData?.totalCount ?? 0,
          onFetch: notifier.onFetch,
          onRefresh: notifier.onRefresh,
          padding: EdgeInsets.zero,
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Column(
                children: <Widget>[
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: EdgeInsets.only(right: 12.0.w),
                      child: CloseButton(
                        onPressed: () => pop(context),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.grey.shade200,
                          iconSize: 20.0.spMin,
                        ),
                      ),
                    ),
                  ),
                  _ProfileImage(profile.photoFileUri),
                  16.0.verticalSpace,
                  Text(
                    profile.name,
                    style: TextStyle(
                      fontSize: 16.0.spMin,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  4.0.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        Icons.pin_drop_outlined,
                        color: Colors.grey.shade600,
                        size: 18.0.spMin,
                      ),
                      Text(
                        profile.neighborhood,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12.0.spMin,
                        ),
                      ),
                    ],
                  ),
                  24.0.verticalSpace,
                  Row(
                    spacing: 32.0.w,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      _BuildColumn(
                        icon: CupertinoIcons.question_circle,
                        count: profile.completedJobCount.toString(),
                        text: 'Help offers',
                      ),
                      _BuildColumn(
                        icon: Icons.star_outline,
                        count: profile.averageRating.toString(),
                        text: 'Star',
                      ),
                    ],
                  ),
                  32.0.verticalSpace,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                    child: InkWell(
                      onTap: () {},
                      child: Row(
                        children: <Widget>[
                          Text(
                            'Review & Rating',
                            style: TextStyle(
                              fontSize: 16.0.spMin,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          if (reviewData?.data.isNotEmpty ?? false)
                            Text(
                              'View all',
                              style: TextStyle(
                                fontSize: 12.0.spMin,
                                fontWeight: FontWeight.w500,
                                color: epicBlue,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (async.isLoading &&
                      (async.valueOrNull?.data.isEmpty ?? false))
                    const ServiceLoadingListView()
                  else if (async.hasError && !async.isLoading)
                    SizedBox(
                      height: 400.0.h,
                      child: NetworkErrorWidget(
                        error: async.error!,
                        stackTrace: async.stackTrace!,
                        actionCallback: notifier.onRetry,
                      ),
                    )
                  else if (async.valueOrNull?.data.isEmpty ?? false)
                    Container(
                      margin: EdgeInsets.all(16.0.w),
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.0.w,
                        vertical: 28.0.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(14.0.r),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.rate_review_outlined,
                            size: 40.0.spMin,
                            color: Colors.grey.shade600,
                          ),
                          16.0.verticalSpace,
                          Text(
                            'No reviews yet',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16.0.spMin,
                            ),
                          ),
                          8.0.verticalSpace,
                          Text(
                            'Be the first to book this vendor and leave a review.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.0.spMin,
                              color: Colors.grey.shade700,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          itemBuilder: (context, int index) {
            final review = reviewData!.data.elementAt(index);

            return ReviewCard(
              index: index,
              review: review,
            );
          },
        ),
      ),
    );
  }
}

class _BuildColumn extends StatelessWidget {
  const _BuildColumn({
    required this.icon,
    required this.text,
    required this.count,
  });

  final IconData icon;
  final String text;
  final String count;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          padding: EdgeInsets.all(8.0.w),
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color: Colors.grey.shade200.withValues(alpha: .8),
          ),
          child: Icon(
            icon,
            size: 20.0.spMin,
            color: Colors.black54,
          ),
        ),
        Text(
          count,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20.0.spMin,
          ),
        ),
        Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 11.0.spMin,
          ),
        ),
      ],
    );
  }
}

class _ProfileImage extends StatelessWidget {
  const _ProfileImage(this.imageUrl);

  final String imageUrl;

  void _onView(BuildContext context) {
    if (imageUrl.isEmpty) return;
    navigateWithFade(context, PhotoPreviewPage(imageUrls: [imageUrl]));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: <Widget>[
        GestureDetector(
          onTap: () => _onView(context),
          child: Hero(
            tag: imageUrl,
            child: ProfileImage(
              imageUrl: imageUrl,
              dimension: 124.0.w,
            ),
          ),
        ),

        /// The star icon button
        Container(
          padding: EdgeInsets.all(2.5.w),
          decoration: ShapeDecoration(
            shape: const CircleBorder(),
            color: Theme.of(context).scaffoldBackgroundColor,
          ),
          child: Container(
            padding: EdgeInsets.all(6.0.sp),
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: epicBlue,
            ),
            child: Icon(
              size: 18.0.sp,
              color: Colors.white,
              Icons.star,
            ),
          ),
        )
      ],
    );
  }
}
