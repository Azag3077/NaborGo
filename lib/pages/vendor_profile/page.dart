import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/animated_widgets.dart';
import '../../components/buttons.dart';
import '../../components/image.dart';
import '../../components/network_error_widget.dart';
import '../../components/scrollview.dart';
import '../../constants/color_constants.dart';
import '../../data/models/vendor_profile.dart';
import '../../data/models/vendor_service.dart';
import '../../routers/router.dart';
import '../../screens/image_viewer/page.dart';
import '../order_details/components/gallery.dart';
import 'components/animated_banner.dart';
import 'components/review_view.dart';
import 'providers/vendor_profile_provider.dart';
import 'providers/vendor_reviews_provider.dart';
import 'vendor_reviews_page.dart';

class VendorProfilePage extends ConsumerWidget {
  const VendorProfilePage({super.key});

  static const routeName = 'vendor-profile';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isComplete = ref.watch(isCompleteStateProvider);
    final isSilentlyReloading = ref.watch(isSilentlyReloadingStateProvider);

    final args = ModalRoute.of(context)!.settings.arguments as (
      VendorService,
      int,
      String
    );
    final service = args.$1;
    final serviceId = args.$2;
    final agentNoun = args.$3;
    final id = service.id;
    final completedJobCount = service.completedJobCount;

    final profileAsyncValue = ref
        .watch(vendorProfileFutureNotifierProvider((id, serviceId, agentNoun)));
    final reviewAsyncValue = ref.watch(vendorReviewsFutureNotifierProvider(id));

    final profileNotifier = ref.read(
        vendorProfileFutureNotifierProvider((id, serviceId, agentNoun))
            .notifier);
    final reviewNotifier =
        ref.read(vendorReviewsFutureNotifierProvider(id).notifier);

    final isLoading = profileAsyncValue.isLoading || reviewAsyncValue.isLoading;
    final hasValue = profileAsyncValue.hasValue && reviewAsyncValue.hasValue;

    if (isLoading && !hasValue) {
      return Scaffold(
        appBar: AppBar(title: const Text('Vendor Profile')),
        body: Center(
          child: CircularProgressIndicator(
            color: epicBlue,
            strokeCap: StrokeCap.round,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          ),
        ),
      );
    }

    if (profileAsyncValue.hasError || reviewAsyncValue.hasError) {
      return Scaffold(
        appBar: AppBar(title: const Text('Vendor Profile')),
        body: Padding(
          padding: EdgeInsets.only(top: 100.0.h),
          child: NetworkErrorWidget(
            error: profileAsyncValue.error ?? reviewAsyncValue.error!,
            stackTrace:
                profileAsyncValue.stackTrace ?? reviewAsyncValue.stackTrace!,
            actionCallback: () {
              ref.invalidate(vendorProfileFutureNotifierProvider(
                  (id, serviceId, agentNoun)));
              ref.invalidate(vendorReviewsFutureNotifierProvider(id));
            },
          ),
        ),
      );
    }

    final profile = profileAsyncValue.value!;
    final reviewData = reviewAsyncValue.value!;
    final displayName = profile.name.trim().isNotEmpty == true
        ? profile.name.trim()
        : '${profile.vendor.user.firstName} ${profile.vendor.user.lastName}'
            .trim();

    return Scaffold(
      appBar: AppBar(
        title: _AppBarTitle(
          name: displayName,
          serviceAction: profile.serviceAction!,
          rating: service.rating,
          totalReviews: service.totalReviewCount,
          isVerified: true,
        ),
        actions: serviceId == -1
            ? [
                Padding(
                  padding: EdgeInsets.only(right: 8.0.w),
                  child: Container(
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
                ),
              ]
            : null,
      ),
      body: Column(
        children: <Widget>[
          CustomAnimatedSwitcher(
            value: isSilentlyReloading && isLoading,
            child: LinearProgressIndicator(
              color: epicBlue,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              minHeight: 2.0.h,
            ),
          ),
          Expanded(
            child: PaginatedScrollView(
              data: reviewData.data,
              totalCount: reviewData.totalCount,
              onFetch: reviewNotifier.onFetch,
              onRefresh: () async {
                ref.invalidate(vendorProfileFutureNotifierProvider(
                    (id, serviceId, agentNoun)));
                return reviewNotifier.onRefresh();
              },
              padding: EdgeInsets.fromLTRB(6.0.w, 0, 6.0.w, 24.0.h),
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.0.w,
                      vertical: 8.0.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (!isSilentlyReloading &&
                            profileAsyncValue.value!.existingOrder != null)
                          AnimatedAlertBanner1(
                            serviceName: profile.serviceAction,
                            onComplete: profileNotifier.onComplete,
                            target: isComplete ? 1 : null,
                            callback: () => profileNotifier.onRequest(context),
                          ),
                        GestureDetector(
                          onTap: () {
                            navigateWithFade(
                              context,
                              PhotoPreviewPage(imageUrls: [service.photoUri]),
                            );
                          },
                          child: ImageLoader1(
                            service.photoUri,
                            height: 180.0.h,
                            width: double.infinity,
                            fit: BoxFit.contain,
                            radius: 16.0.r,
                            rounded: true,
                          ),
                        ),
                        8.0.verticalSpace,

                        // ===== Service chip + rating pill (outside image)
                        Row(
                          children: <Widget>[
                            _ServiceChip(text: profile.serviceAction!),
                            8.0.horizontalSpace,
                            if (service.rating != null)
                              _RatingPill(
                                rating: service.rating!,
                                totalReviews: service.totalReviewCount,
                              ),
                          ],
                        ),

                        12.0.verticalSpace,
                        if (completedJobCount > 0) ...[
                          _JobsCompletedCard(count: completedJobCount),
                          12.0.verticalSpace,
                        ],
                        if (profile.vendor.formattedAddress != null)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Icon(
                                Icons.location_on_rounded,
                                color: epicBlue,
                                size: 18.0.sp,
                              ),
                              6.0.horizontalSpace,
                              Expanded(
                                child: Text(
                                  profile.vendor.formattedAddress!,
                                  style: TextStyle(
                                    fontSize: 12.0.spMin,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.grey.shade600,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              8.0.horizontalSpace,
                              InkWell(
                                onTap: () => profileNotifier.onViewOnMap(
                                    profile.vendor.formattedAddress!),
                                borderRadius: BorderRadius.circular(6.0.r),
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    left: 8.0.w,
                                    right: 8.0.w,
                                    top: 0,
                                    bottom: 4.0.h,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Icon(
                                        Icons.map_outlined,
                                        color: epicBlue,
                                        size: 16.0.sp,
                                      ),
                                      4.0.horizontalSpace,
                                      Text(
                                        'View on map',
                                        style: TextStyle(
                                          fontSize: 12.0.spMin,
                                          fontWeight: FontWeight.w600,
                                          color: epicBlue,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        if (profile.vendor.formattedAddress != null)
                          12.0.verticalSpace,
                        Text(
                          'About',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 18.0.spMin,
                            height: 1.2,
                          ),
                        ),
                        4.0.verticalSpace,
                        Text(
                          profile.description,
                          style: TextStyle(
                            fontSize: 14.0.spMin,
                            height: 1.2,
                          ),
                        ),
                        16.0.verticalSpace,

                        Text(
                          'Media',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 18.0.spMin,
                            height: 1.2,
                          ),
                        ),
                        4.0.verticalSpace,
                        ImageGallery(profile.medias),
                        16.0.verticalSpace,

                        // Pricing Section
                        if (profile.vendorPricing != null &&
                            (profile.vendorPricing!.isFixed ||
                                profile.vendorPricing!.isStartingFrom)) ...[
                          Text(
                            'Pricing',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 18.0.spMin,
                              height: 1.2,
                            ),
                          ),
                          8.0.verticalSpace,
                          _PricingCard(
                            pricing: profile.vendorPricing!,
                            ref: ref,
                            arg: (id, serviceId, agentNoun),
                          ),
                          16.0.verticalSpace,
                        ],

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Reviews',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 18.0.spMin,
                                height: 1.2,
                              ),
                            ),
                            if (reviewData.totalCount > 3)
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => VendorReviewsPage(
                                        vendorId: id,
                                        totalReviews: reviewData.totalCount,
                                      ),
                                    ),
                                  );
                                },
                                child: Row(
                                  children: [
                                    Text(
                                      'View all ${reviewData.totalCount}',
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w600,
                                        color: epicBlue,
                                      ),
                                    ),
                                    SizedBox(width: 4.w),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 16.sp,
                                      color: epicBlue,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        4.0.verticalSpace,
                        if (reviewData.data.isEmpty)
                          Container(
                            margin: EdgeInsets.only(top: 12.0.h),
                            padding: EdgeInsets.all(16.0.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16.0.r),
                              border: Border.all(
                                color: Colors.grey.shade200,
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 8,
                                  spreadRadius: 0,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(12.0.sp),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.orange.shade400,
                                        Colors.orange.shade600,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(12.0.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.orange.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.star_rounded,
                                    size: 28.0.sp,
                                    color: Colors.white,
                                  ),
                                ),
                                16.0.horizontalSpace,
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'No reviews yet',
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      4.0.verticalSpace,
                                      Text(
                                        'This vendor is new to our platform.\nBe the first to work with them and share your experience!',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          color: Colors.grey.shade600,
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
                    ),
                  ),
                ),
              ],
              itemBuilder: (context, int index) {
                // Limit to 3 reviews
                if (index >= 3) {
                  return const SizedBox.shrink();
                }

                final review = reviewData.data.elementAt(index);

                return ReviewCard(
                  index: index,
                  review: review,
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (!isLoading && serviceId != -1)
            SafeArea(
              child: Container(
                padding: EdgeInsets.all(16.0.sp),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: borderColor,
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: CustomFilledButton(
                  text: profileAsyncValue.value!.existingOrder == null
                      ? 'Make a request'
                      : 'View current request',
                  onPressed: () => profileNotifier.onRequest(context),
                ),
              )
                  .animate()
                  .fadeIn(duration: 800.ms, curve: Curves.easeOut)
                  .slideY(
                    begin: 0.3,
                    end: 0.0,
                    duration: 800.ms,
                    curve: Curves.easeOut,
                  )
                  .then()
                  .slideY(
                    begin: 0.0,
                    end: -0.02,
                    duration: 200.ms,
                    curve: Curves.easeOut,
                  )
                  .slideY(
                    begin: -0.02,
                    end: 0.0,
                    duration: 150.ms,
                    curve: Curves.easeIn,
                  ),
            ),
        ],
      ),
    );
  }
}

class _AppBarTitle extends StatelessWidget {
  const _AppBarTitle({
    required this.name,
    required this.serviceAction,
    required this.rating,
    required this.totalReviews,
    this.isVerified = false,
  });

  final String name;
  final String serviceAction;
  final double? rating;
  final int? totalReviews;
  final bool isVerified;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 4.0.w, right: 8.0.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16.5.spMin,
                  height: 1.1,
                ),
              ),
              if (isVerified) ...[
                6.0.horizontalSpace,
                Icon(
                  Icons.check_circle,
                  size: 16.0.sp,
                  color: epicBlue,
                ),
              ],
            ],
          ),
          2.0.verticalSpace,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                serviceAction,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.0.spMin,
                  color: Colors.grey.shade700,
                  height: 1.1,
                ),
              ),
              if (rating != null) ...<Widget>[
                8.0.horizontalSpace,
                Icon(Icons.star, size: 14.0.sp, color: starColor),
                2.0.horizontalSpace,
                Text(
                  rating!.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 12.0.spMin,
                    color: Colors.grey.shade800,
                    fontWeight: FontWeight.w600,
                    height: 1.1,
                  ),
                ),
                if ((totalReviews ?? 0) > 0) ...<Widget>[
                  4.0.horizontalSpace,
                  Text(
                    '($totalReviews)',
                    style: TextStyle(
                      fontSize: 11.0.spMin,
                      color: Colors.grey.shade600,
                      height: 1.1,
                    ),
                  ),
                ],
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Modern service pill (e.g. Cleaning)
class _ServiceChip extends StatelessWidget {
  const _ServiceChip({
    required this.text,
    this.icon,
  });

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.0.w, vertical: 6.0.h),
      decoration: BoxDecoration(
        color: epicBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20.0.r),
        border: Border.all(
          color: epicBlue.withValues(alpha: 0.3),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 14.0.sp,
              color: epicBlue,
            ),
            6.0.horizontalSpace,
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 13.0.spMin,
              fontWeight: FontWeight.w600,
              color: epicBlue,
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingPill extends StatelessWidget {
  const _RatingPill({
    required this.rating,
    this.totalReviews,
  });

  final double rating;
  final int? totalReviews;

  @override
  Widget build(BuildContext context) {
    final int count = totalReviews ?? 0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.0.w, vertical: 6.0.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.yellow.shade100,
            Colors.yellow.shade200,
          ],
        ),
        borderRadius: BorderRadius.circular(20.0.r),
        border: Border.all(
          color: Colors.orange.shade200,
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            size: 16.0.sp,
            color: Colors.orange.shade700,
          ),
          4.0.horizontalSpace,
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              fontSize: 13.5.spMin,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          if (count > 0) ...[
            6.0.horizontalSpace,
            Text(
              '($count ${count == 1 ? 'review' : 'reviews'})',
              style: TextStyle(
                fontSize: 12.0.spMin,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _JobsCompletedCard extends StatelessWidget {
  const _JobsCompletedCard({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.0.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0.r),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.0.sp),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  epicBlue.withOpacity(0.9),
                  epicBlue,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12.0.r),
              boxShadow: [
                BoxShadow(
                  color: epicBlue.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              Icons.workspace_premium_rounded,
              size: 28.0.sp,
              color: Colors.white,
            ),
          ),
          16.0.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jobs Completed',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                    letterSpacing: 0.2,
                  ),
                ),
                4.0.verticalSpace,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      count.toString(),
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                        height: 1,
                      ),
                    ),
                    4.0.horizontalSpace,
                    Padding(
                      padding: EdgeInsets.only(bottom: 3.0.h),
                      child: Text(
                        count == 1 ? 'job' : 'jobs',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade600,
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

void _showPricingDetails(BuildContext context, VendorPricing pricing,
    WidgetRef ref, (String, int, String) arg) {
  // Store the parent context to use after modal is closed
  final parentContext = context;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (modalContext) => Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(modalContext).size.height * 0.8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 12.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: epicBlue.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    pricing.isFixed
                        ? Icons.receipt_long_rounded
                        : Icons.trending_up_rounded,
                    color: epicBlue,
                    size: 24.sp,
                  ),
                ),
                12.0.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Price List',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      2.0.verticalSpace,
                      Text(
                        pricing.isFixed ? 'Fixed Price' : 'Starting From',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: epicBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(modalContext),
                  icon: Icon(Icons.close_rounded, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),

          Divider(height: 1, color: Colors.grey.shade200),

          // Content
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (pricing.isStartingFrom) ...[
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            epicBlue.withOpacity(0.1),
                            epicBlue.withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: epicBlue.withOpacity(0.3)),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Starting From',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          8.0.verticalSpace,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '₦',
                                style: TextStyle(
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.w800,
                                  color: epicBlue,
                                ),
                              ),
                              4.0.horizontalSpace,
                              Text(
                                pricing.startingPrice!.toStringAsFixed(0),
                                style: TextStyle(
                                  fontSize: 42.sp,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ] else if (pricing.isFixed &&
                      pricing.priceItems.isNotEmpty) ...[
                    ...pricing.priceItems.where((item) => item.isActive).map(
                          (item) => GestureDetector(
                            onTap: () async {
                              Navigator.pop(modalContext);
                              // Wait for modal to fully close before opening the next one
                              await Future.delayed(
                                  const Duration(milliseconds: 300));
                              if (parentContext.mounted) {
                                ref
                                    .read(
                                        vendorProfileFutureNotifierProvider(arg)
                                            .notifier)
                                    .onRequest(parentContext,
                                        selectedPriceItem: item);
                              }
                            },
                            child: Container(
                              margin: EdgeInsets.only(bottom: 12.h),
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(color: Colors.grey.shade200),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 6.w,
                                    height: 50.h,
                                    decoration: BoxDecoration(
                                      color: epicBlue,
                                      borderRadius: BorderRadius.circular(3.r),
                                    ),
                                  ),
                                  16.0.horizontalSpace,
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item.name,
                                                style: TextStyle(
                                                  fontSize: 16.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                            ),
                                            if (item.isNegotiable) ...[
                                              8.0.horizontalSpace,
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 8.w,
                                                  vertical: 4.h,
                                                ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      epicBlue.withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          6.r),
                                                  border: Border.all(
                                                    color: epicBlue
                                                        .withOpacity(0.3),
                                                    width: 1,
                                                  ),
                                                ),
                                                child: Text(
                                                  'Negotiable',
                                                  style: TextStyle(
                                                    fontSize: 11.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color: epicBlue,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        6.0.verticalSpace,
                                        Row(
                                          children: [
                                            Text(
                                              '₦${item.amount.toStringAsFixed(0)}',
                                              style: TextStyle(
                                                fontSize: 20.sp,
                                                fontWeight: FontWeight.w800,
                                                color: epicBlue,
                                              ),
                                            ),
                                            const Spacer(),
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 12.w,
                                                vertical: 6.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color: epicBlue,
                                                borderRadius:
                                                    BorderRadius.circular(8.r),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    'Request',
                                                    style: TextStyle(
                                                      fontSize: 12.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  4.0.horizontalSpace,
                                                  Icon(
                                                    Icons.arrow_forward_rounded,
                                                    color: Colors.white,
                                                    size: 12.sp,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                  ],

                  // Notes if available
                  if (pricing.notes != null && pricing.notes!.isNotEmpty) ...[
                    16.0.verticalSpace,
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: Colors.amber.shade200),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 20.sp,
                            color: Colors.amber.shade700,
                          ),
                          12.0.horizontalSpace,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Note',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.grey.shade800,
                                  ),
                                ),
                                4.0.verticalSpace,
                                Text(
                                  pricing.notes!,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: Colors.grey.shade700,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// Pricing Card Widget
class _PricingCard extends ConsumerWidget {
  const _PricingCard(
      {required this.pricing, required this.ref, required this.arg});

  final VendorPricing pricing;
  final WidgetRef ref;
  final (String, int, String) arg;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(
            pricing.isFixed
                ? Icons.receipt_long_rounded
                : Icons.trending_up_rounded,
            color: epicBlue,
            size: 20.sp,
          ),
          12.0.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pricing.isFixed ? 'Fixed Price' : 'Starting From',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
                if (pricing.isStartingFrom) ...[
                  2.0.verticalSpace,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₦',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: epicBlue,
                        ),
                      ),
                      2.0.horizontalSpace,
                      Text(
                        pricing.startingPrice!.toStringAsFixed(0),
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  2.0.verticalSpace,
                  Row(
                    children: [
                      Text(
                        '${pricing.priceItems.where((item) => item.isActive).length} Services',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      if (pricing.priceItems.any(
                          (item) => item.isActive && item.isNegotiable)) ...[
                        8.0.horizontalSpace,
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 6.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: epicBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4.r),
                            border: Border.all(
                              color: epicBlue.withOpacity(0.3),
                              width: 0.5,
                            ),
                          ),
                          child: Text(
                            'Negotiable',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                              color: epicBlue,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
          // View Button - only for Fixed pricing
          if (pricing.isFixed) ...[
            12.0.horizontalSpace,
            GestureDetector(
              onTap: () => _showPricingDetails(context, pricing, ref, arg),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: epicBlue,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    4.0.horizontalSpace,
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 14.sp,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
