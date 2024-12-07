import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/error_widget.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../data/models/review.dart';
import '../vendor_profile_provider.dart';

class ReviewsTab extends ConsumerWidget {
  const ReviewsTab(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsyncValue = ref.watch(vendorReviewsFutureNotifierProvider(id));
    final notifier = ref.read(vendorReviewsFutureNotifierProvider(id).notifier);

    return stateAsyncValue.when(
      skipLoadingOnRefresh: false,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (Object error, StackTrace stackTrace) {
        return FutureErrorWidget(
          error: error,
          stackTrace: stackTrace,
          actionCallback: () =>
              ref.invalidate(vendorReviewsFutureNotifierProvider),
        );
      },
      data: (data) {
        if (data.isEmpty) {
          Center(
            child: Padding(
              padding: EdgeInsets.all(16.0.sp),
              child: Column(
                children: <Widget>[
                  SizedBox(height: 16.0.h),
                  Icon(
                    Icons.blinds_closed,
                    color: Colors.grey.shade300,
                    size: 72.0,
                  ),
                  const Text('No reviews yet'),
                ],
              ),
            ),
          );
        }

        final isRefreshing = stateAsyncValue.isRefreshing;

        return NotificationListener<ScrollNotification>(
          onNotification: notifier.onNotification,
          child: CustomScrollView(
            slivers: <Widget>[
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.all(8.0.sp),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.0.r),
                    color: epicBlue.withOpacity(.08),
                  ),
                  child: Text(
                    'Work4MeText.vendorListSubtitle',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: epicBlue),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: SizedBox(height: 16.0.h)),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  // childCount: data.length + (isRefreshing ? 1 : 0),
                  childCount: 30,
                  (BuildContext context, int index) {
                    return ListTile(title: Text('Azag item $index'));
                    final review = data.elementAt(index);
                    if (index == data.length && isRefreshing) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.0.h),
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 3.0.w,
                            strokeCap: StrokeCap.round,
                            backgroundColor: epicBlueSecondary,
                            color: epicBlue,
                          ),
                        ),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            _buildProfileImage(review),
                            SizedBox(width: 8.0.w),
                            Expanded(
                              child: Text(
                                review.fullname,
                                style: Work4MeTextStyle.body2SemiBold,
                              ),
                            ),
                            ...List.generate(
                              5,
                              (index) => Icon(
                                Icons.star,
                                size: 16.sp,
                                color: review.rating >= index + 1
                                    ? starFillColor
                                    : starHintColor,
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(review.comment),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    // return ListView.separated(
    //   itemCount: reviews.length,
    //   separatorBuilder: (_, __) => SizedBox(height: 16.0.h),
    //   itemBuilder: (context, index) {
    //     final review = reviews[index];
    //     return Column(
    //       crossAxisAlignment: CrossAxisAlignment.start,
    //       children: <Widget>[
    //         Row(
    //           children: <Widget>[
    //             _buildProfileImage(review),
    //             SizedBox(width: 8.0.w),
    //             Expanded(
    //               child: Text(
    //                 review.fullname,
    //                 style: Work4MeTextStyle.body2SemiBold,
    //               ),
    //             ),
    //             ...List.generate(
    //               5,
    //               (index) => Icon(
    //                 Icons.star,
    //                 size: 16.sp,
    //                 color: review.rating >= index + 1
    //                     ? starFillColor
    //                     : starHintColor,
    //               ),
    //             ),
    //           ],
    //         ),
    //         Padding(
    //           padding: const EdgeInsets.all(8.0),
    //           child: Text(review.comment),
    //         ),
    //       ],
    //     );
    //   },
    // );
  }

  Widget _buildProfileImage(Review review) {
    return CircleAvatar(
      backgroundColor: profilePicBgColor,
      child: review.profilePic != null
          ? Image.asset(review.profilePic!)
          : FittedBox(
              child: Text(
                review.fullname.substring(0, 1).toUpperCase(),
                style: Work4MeTextStyle.h6Medium.copyWith(color: whiteText),
              ),
            ),
    );
  }
}

class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
