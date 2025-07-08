import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/place_holders.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../data/models/review.dart';

// class ReviewView extends ConsumerWidget {
//   const ReviewView(this.id, {super.key});
//
//   final String id;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final stateAsyncValue = ref.watch(vendorReviewsFutureNotifierProvider(id));
//     final _ = ref.read(vendorReviewsFutureNotifierProvider(id).notifier);
//
//     return stateAsyncValue.when(
//       loading: () => const Center(child: CircularProgressIndicator()),
//       error: (Object error, StackTrace stackTrace) {
//         return SizedBox(
//           height: 200.0.h,
//           child: FutureErrorWidget(
//             error: error,
//             stackTrace: stackTrace,
//             actionCallback: () =>
//                 ref.invalidate(vendorReviewsFutureNotifierProvider),
//           ),
//         );
//       },
//       data: (data) {
//         if (data.isEmpty) {
//           return Center(
//             child: Padding(
//               padding: EdgeInsets.all(16.0.sp),
//               child: Column(
//                 children: <Widget>[
//                   SizedBox(height: 16.0.h),
//                   Icon(
//                     Icons.blinds_closed,
//                     color: Colors.grey.shade300,
//                     size: 72.0,
//                   ),
//                   const Text('No reviews yet'),
//                 ],
//               ),
//             ),
//           );
//         }
//
//         final isRefreshing = stateAsyncValue.isRefreshing;
//
//         return CustomScrollView(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           slivers: <Widget>[
//             SliverList(
//               delegate: SliverChildBuilderDelegate(
//                 childCount: data.length + (isRefreshing ? 1 : 0),
//                 (context, index) {
//                   if (index == data.length && isRefreshing) {
//                     return Padding(
//                       padding: EdgeInsets.symmetric(vertical: 16.0.h),
//                       child: Center(
//                         child: CircularProgressIndicator(
//                           strokeWidth: 3.0.w,
//                           strokeCap: StrokeCap.round,
//                           backgroundColor: epicBlueSecondary,
//                           color: epicBlue,
//                         ),
//                       ),
//                     );
//                   }
//
//                   final review = data.elementAt(index);
//                   return ReviewCard(
//                     index: index,
//                     review: review,
//                   );
//                 },
//               ),
//             )
//           ],
//         );
//       },
//     );
//   }
// }

class ReviewCard extends StatelessWidget {
  const ReviewCard({
    super.key,
    required this.index,
    required this.review,
  });

  final int index;
  final Review review;

  Widget _buildProfileImage() {
    final index = this.index % Colors.primaries.length;

    return CircleAvatar(
      backgroundColor: Colors.primaries.elementAt(index),
      child: review.profilePic != null
          ? ImageLoader(
              review.profilePic!,
              clipBehavior: Clip.hardEdge,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
            )
          : FittedBox(
              child: Padding(
                padding: EdgeInsets.all(8.0.sp),
                child: Text(
                  review.fullname.substring(0, 1).toUpperCase(),
                  style: Work4MeTextStyle.h6Medium.copyWith(color: whiteText),
                ),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8.0.w,
        vertical: 8.0.h,
      ),
      margin: EdgeInsets.only(bottom: 16.0.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0),
        color: Colors.grey.shade100,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SizedBox(width: 8.0.w),
              _buildProfileImage(),
              SizedBox(width: 8.0.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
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
                                ? const Color(0xFFFED360)
                                : starHintColor,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '2 days ago',
                      style: TextStyle(
                        height: 1.0,
                        fontSize: 12.0.spMin,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              review.comment,
              style: TextStyle(
                fontSize: 14.0.spMin,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF464646),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
