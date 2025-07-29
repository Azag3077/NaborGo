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
import '../../data/models/vendor_service.dart';
import '../order_details/components/gallery.dart';
import 'components/animated_banner.dart';
import 'components/review_view.dart';
import 'providers/vendor_profile_provider.dart';
import 'providers/vendor_reviews_provider.dart';

class VendorProfilePage extends ConsumerWidget {
  const VendorProfilePage({super.key});

  static const routeName = 'vendor-profile';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isComplete = ref.watch(isCompleteStateProvider);
    final isSilentlyReloading = ref.watch(isSilentlyReloadingStateProvider);

    final service = ModalRoute.of(context)!.settings.arguments as VendorService;
    final id = service.id;

    final profileProvider = vendorProfileFutureNotifierProvider(id);
    final reviewProvider = vendorReviewsFutureNotifierProvider(id);

    final profileAsyncValue = ref.watch(profileProvider);
    final reviewAsyncValue = ref.watch(reviewProvider);

    final profileNotifier = ref.read(profileProvider.notifier);
    final reviewNotifier = ref.read(reviewProvider.notifier);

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
              ref.invalidate(profileProvider);
              ref.invalidate(reviewProvider);
            },
          ),
        ),
      );
    }

    final profile = profileAsyncValue.value!;
    final reviewData = reviewAsyncValue.value!;

    return Scaffold(
      appBar: AppBar(title: const Text('Vendor Profile')),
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
                ref.invalidate(profileProvider);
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

                        ImageLoader1(
                          service.photoUri,
                          height: 180.0.h,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          radius: 12.0.r,
                        ),
                        8.0.verticalSpace,
                        Text(
                          profile.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 24.0.spMin,
                            height: 1.2,
                          ),
                        ),
                        6.0.verticalSpace,
                        if (service.rating != null)
                          Row(
                            children: <Widget>[
                              Icon(
                                Icons.star,
                                color: starColor,
                                size: 20.0.sp,
                              ),
                              Text(
                                '${service.rating} '
                                '(${service.totalReviewCount} '
                                'review${service.totalReviewCount > 1 ? 's' : ''})',
                                style: TextStyle(
                                  fontSize: 12.0.spMin,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF101010),
                                ),
                              ),
                            ],
                          ),
                        2.0.verticalSpace,
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Row(
                                spacing: 4.0.w,
                                children: <Widget>[
                                  Icon(
                                    Icons.location_on_rounded,
                                    color: epicBlue,
                                    size: 18.0.sp,
                                  ),
                                  Text(
                                    r'Idi-Ishin, Mokola, Ibadan',
                                    style: TextStyle(
                                      fontSize: 12.0.spMin,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => profileNotifier.onViewOnMap(
                                  "GrandCapital Hotel Ikoyi, Ribadu Rd, Ikoyi, Lagos 106104, Lagos"),
                              style: TextButton.styleFrom(
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.0.w,
                                  vertical: 3.0.h,
                                ),
                                minimumSize: Size.zero,
                              ),
                              child: Text(
                                'View on map',
                                style: TextStyle(
                                  fontSize: 12.0.spMin,
                                  fontWeight: FontWeight.w500,
                                  color: epicBlue,
                                ),
                              ),
                            ),
                          ],
                        ),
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

                        ///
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

                        Text(
                          'Reviews',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 18.0.spMin,
                            height: 1.2,
                          ),
                        ),
                        4.0.verticalSpace,
                        if (reviewData.data.isEmpty)
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 16.0.h),
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(horizontal: 24.0.w, vertical: 32.0.h),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16.0.r),
                                border: Border.all(color: Colors.grey.shade300),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.1),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.rate_review_outlined,
                                    size: 42.0.spMin,
                                    color: Colors.grey.shade600,
                                  ),
                                  20.0.verticalSpace,
                                  Text(
                                    'No reviews yet',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 17.0.spMin,
                                    ),
                                  ),
                                  10.0.verticalSpace,
                                  Text(
                                    'Be the first to book this vendor and leave a review.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14.0.spMin,
                                      color: Colors.grey.shade700,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            )
                                .animate()
                                .fadeIn(duration: 600.ms)
                                .slideY(begin: 0.15, end: 0.0, duration: 600.ms, curve: Curves.easeOut),
                          ),


                      ],
                    ),
                  ),
                ),
              ],
              itemBuilder: (context, int index) {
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
