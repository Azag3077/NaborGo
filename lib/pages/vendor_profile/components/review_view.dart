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
    final int colorIndex = this.index % Colors.primaries.length;

    return CircleAvatar(
      radius: 18.0,
      backgroundColor: Colors.primaries.elementAt(colorIndex).shade400,
      child: review.profilePic != null
          ? ClipOval(
              child: ImageLoader(
                review.profilePic!,
                fit: BoxFit.cover,
                width: 36.0,
                height: 36.0,
              ),
            )
          : Text(
              (review.fullname.isNotEmpty
                      ? review.fullname.substring(0, 1)
                      : '?')
                  .toUpperCase(),
              style: Work4MeTextStyle.h6Medium.copyWith(color: whiteText),
            ),
    );
  }

  Widget _buildStars() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (i) => Icon(
          Icons.star,
          size: 14.sp,
          color: review.rating >= i + 1
              ? const Color(0xFFFED360)
              : starHintColor,
        ),
      ),
    );
  }

  String _formatDate() {
    final DateTime now = DateTime.now();
    final Duration diff = now.difference(review.createdOn);

    if (diff.inDays >= 1) {
      return '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
    } else if (diff.inHours >= 1) {
      return '${diff.inHours}h ago';
    } else if (diff.inMinutes >= 1) {
      return '${diff.inMinutes}m ago';
    } else {
      return 'just now';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.0.w, vertical: 12.0.h),
      margin: EdgeInsets.only(bottom: 16.0.h),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Header row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildProfileImage(),
              SizedBox(width: 10.0.w),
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
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          _formatDate(),
                          style: TextStyle(
                            fontSize: 11.0.spMin,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.0.h),
                    _buildStars(),
                  ],
                ),
              ),
            ],
          ),

          // Comment
          if (review.comment.isNotEmpty) ...[
            SizedBox(height: 10.0.h),
            Text(
              review.comment,
              style: TextStyle(
                fontSize: 14.0.spMin,
                color: const Color(0xFF464646),
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
