import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/network_error_widget.dart';
import '../../components/scrollview.dart';
import '../../constants/color_constants.dart';
import '../../data/models/offer.dart';
import '../../data/network/api_services/user.dart';
import '../../routers/app_routes.dart';
import '../../routers/router.dart';
import '../../screens/chat/components/profile_image.dart';
import '../../screens/home_screen/customer/components/home_card.dart';
import '../../screens/image_viewer/page.dart';
import '../../utils/providers.dart';
import '../../utils/snack_bar.dart';
import '../help_feed/community/provider.dart';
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
    
    // Get current user's ID to prevent blocking themselves
    final currentUserId = ref.watch(userProfileProvider)?.id;
    final isOwnProfile = currentUserId == profile.userId;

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
                  /// Header with gradient background
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          epicBlue.withValues(alpha: 0.1),
                          Colors.white,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.7],
                      ),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(left: 12.0.w, right: 12.0.w, top: 8.h),
                          child: Row(
                            mainAxisAlignment: isOwnProfile ? MainAxisAlignment.end : MainAxisAlignment.spaceBetween,
                            children: [
                              if (!isOwnProfile)
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.08),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: TextButton.icon(
                                    onPressed: () => _showBlockConfirmation(context, ref, profile),
                                    icon: Icon(Icons.block, color: pryRed, size: 18.sp),
                                    label: Text(
                                      'Block',
                                      style: TextStyle(
                                        color: pryRed,
                                        fontSize: 14.spMin,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                                    ),
                                  ),
                                ),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.08),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: CloseButton(
                                  onPressed: () => pop(context),
                                  style: IconButton.styleFrom(
                                    iconSize: 20.0.spMin,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        8.h.verticalSpace,
                        _ProfileImage(profile.photoFileUri),
                        16.0.verticalSpace,
                        Text(
                          profile.name,
                          style: TextStyle(
                            fontSize: 22.0.spMin,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                        8.0.verticalSpace,
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.location_on_rounded,
                                color: epicBlue,
                                size: 16.0.spMin,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                profile.neighborhood,
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 13.0.spMin,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        24.0.verticalSpace,
                      ],
                    ),
                  ),
                  /// Stats cards
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                    child: Row(
                      spacing: 12.0.w,
                      children: <Widget>[
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(color: Colors.grey.shade200),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(10.w),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF10B981).withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    size: 24.sp,
                                    color: const Color(0xFF10B981),
                                  ),
                                ),
                                12.h.verticalSpace,
                                Text(
                                  profile.completedJobCount.toString(),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 24.0.spMin,
                                    color: Colors.black87,
                                  ),
                                ),
                                4.h.verticalSpace,
                                Text(
                                  'Helped',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 12.0.spMin,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(color: Colors.grey.shade200),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(10.w),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFC107).withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.star_rounded,
                                    size: 24.sp,
                                    color: const Color(0xFFFFC107),
                                  ),
                                ),
                                12.h.verticalSpace,
                                Text(
                                  profile.averageRating?.toString() ?? '0.0',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 24.0.spMin,
                                    color: Colors.black87,
                                  ),
                                ),
                                4.h.verticalSpace,
                                Text(
                                  'Rating',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 12.0.spMin,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  32.0.verticalSpace,
                  /// Reviews section header
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                    child: Row(
                      children: <Widget>[
                        Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            color: epicBlue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Icon(
                            Icons.rate_review_rounded,
                            color: epicBlue,
                            size: 18.sp,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          'Reviews & Ratings',
                          style: TextStyle(
                            fontSize: 18.0.spMin,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                        const Spacer(),
                        if (reviewData?.data.isNotEmpty ?? false)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                            decoration: BoxDecoration(
                              color: epicBlue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Text(
                              'View all',
                              style: TextStyle(
                                fontSize: 12.0.spMin,
                                fontWeight: FontWeight.w600,
                                color: epicBlue,
                              ),
                            ),
                          ),
                      ],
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
                        horizontal: 24.0.w,
                        vertical: 32.0.h,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.grey.shade50,
                            Colors.white,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(16.0.r),
                        border: Border.all(
                          color: Colors.grey.shade200,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: EdgeInsets.all(14.w),
                            decoration: BoxDecoration(
                              color: epicBlue.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.people_outline_rounded,
                              size: 36.0.spMin,
                              color: epicBlue,
                            ),
                          ),
                          20.0.verticalSpace,
                          Text(
                            'No reviews yet',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 18.0.spMin,
                              color: Colors.black87,
                            ),
                          ),
                          10.0.verticalSpace,
                          Text(
                            'This neighbor is new to helping. Your feedback will be their first!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5.spMin,
                              color: Colors.grey.shade600,
                              height: 1.5,
                              fontWeight: FontWeight.w500,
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
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: epicBlue.withValues(alpha: 0.3),
                  width: 4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: epicBlue.withValues(alpha: 0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ProfileImage(
                imageUrl: imageUrl,
                dimension: 124.0.w,
              ),
            ),
          ),
        ),

        /// The star badge
        Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Container(
            padding: EdgeInsets.all(8.sp),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFFC107),
                  const Color(0xFFFFB300),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(
              size: 16.0.sp,
              color: Colors.white,
              Icons.star_rounded,
            ),
          ),
        )
      ],
    );
  }
}

void _showBlockConfirmation(
  BuildContext context,
  WidgetRef ref,
  InterestedHelper profile,
) {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Block Neighbor'),
      content: Text(
        'Are you sure you want to block ${profile.name}? They won\'t be able to see your posts or offer help.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            Navigator.pop(dialogContext); // Close dialog
            
            final response = await UserApiService.blockUser(profile.userId);
            
            if (!context.mounted) return;
            
            if (response.hasError) {
              showSnackBar(
                response.error?.message ?? 'Failed to block neighbor',
                SnackBarType.error,
              );
            } else {
              // Invalidate community feed to refresh
              if (ref.exists(communityTabProvider)) {
                ref.invalidate(communityTabProvider);
              }
              
              // Navigate back to home/community feed - pop all until we reach navigation screen
              Navigator.of(context).popUntil((route) {
                return route.settings.name == AppRoutes.navigation.routeName || route.isFirst;
              });
            }
          },
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('Block'),
        ),
      ],
    ),
  );
}
