import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/scrollview.dart';
import '../../constants/color_constants.dart';
import 'components/review_view.dart';
import 'providers/vendor_reviews_provider.dart';

class VendorReviewsPage extends ConsumerWidget {
  const VendorReviewsPage({
    super.key,
    required this.vendorId,
    required this.totalReviews,
  });

  final String vendorId;
  final int totalReviews;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewAsyncValue = ref.watch(vendorReviewsFutureNotifierProvider(vendorId));
    final reviewNotifier = ref.read(vendorReviewsFutureNotifierProvider(vendorId).notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Reviews ($totalReviews)',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      body: reviewAsyncValue.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 48.sp,
                color: Colors.red,
              ),
              SizedBox(height: 16.h),
              Text(
                'Failed to load reviews',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              TextButton(
                onPressed: () => ref.invalidate(vendorReviewsFutureNotifierProvider(vendorId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (reviewData) {
          if (reviewData.data.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: epicBlue.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.star_rounded,
                      size: 48.sp,
                      color: epicBlue,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    'No reviews yet',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            );
          }

          return PaginatedScrollView(
            data: reviewData.data,
            totalCount: reviewData.totalCount,
            onFetch: reviewNotifier.onFetch,
            onRefresh: reviewNotifier.onRefresh,
            padding: EdgeInsets.symmetric(vertical: 8.h),
            separatorGap: 0,
            itemBuilder: (context, int index) {
              final review = reviewData.data.elementAt(index);

              return ReviewCard(
                index: index,
                review: review,
              );
            },
          );
        },
      ),
    );
  }
}
