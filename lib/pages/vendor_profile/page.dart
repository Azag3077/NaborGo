import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../components/error_widget.dart';
import '../../components/place_holders.dart';
import '../../constants/color_constants.dart';
import '../../data/models/vendor_service.dart';
import 'components/animated_banner.dart';
import 'components/media_view.dart';
import 'components/review_view.dart';
import 'providers/vendor_profile_provider.dart';

class VendorProfilePage extends ConsumerWidget {
  const VendorProfilePage({super.key});

  static const routeName = 'vendor-profile';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ModalRoute.of(context)!.settings.arguments as VendorService;
    final id = service.id;

    final stateAsyncValue = ref.watch(vendorProfileFutureNotifierProvider(id));
    final notifier = ref.read(vendorProfileFutureNotifierProvider(id).notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Vendor Profile')),
      body: stateAsyncValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) {
          return Padding(
            padding: EdgeInsets.only(top: 100.0.h),
            child: FutureErrorWidget(
              error: error,
              stackTrace: stackTrace,
              actionCallback: () =>
                  ref.invalidate(vendorProfileFutureNotifierProvider),
            ),
          );
        },
        data: (profile) {
          return Column(
            children: <Widget>[
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => ref
                      .refresh(vendorProfileFutureNotifierProvider(id).future),
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.0.w,
                      vertical: 8.0.h,
                    ),
                    children: <Widget>[
                      AnimatedAlertBanner(
                        shouldShowBanner: profile.existingOrderId != null,
                        serviceName: profile.serviceAction,
                        callback: () => notifier.onRequest(
                            context, profile.existingOrderId),
                      ),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(12.0),
                        child: ImageLoader(
                          service.photoUri,
                          height: 180.0.h,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      8.0.verticalSpace,
                      Text(
                        profile.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 24.0.sp,
                          height: 1.2,
                        ),
                      ),
                      6.0.verticalSpace,
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.star,
                            color: starColor,
                            size: 20.0.sp,
                          ),
                          Text(
                            '5.0 (322 reviews)',
                            style: TextStyle(
                              fontSize: 12.0.sp,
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
                                    fontSize: 12.0.sp,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'View on map',
                            style: TextStyle(
                              fontSize: 12.0.sp,
                              fontWeight: FontWeight.w500,
                              color: epicBlue,
                            ),
                          ),
                        ],
                      ),
                      12.0.verticalSpace,
                      Text(
                        'About',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 18.0.sp,
                          height: 1.2,
                        ),
                      ),
                      4.0.verticalSpace,
                      Text(
                        profile.description,
                        style: TextStyle(
                          fontSize: 14.0.sp,
                          height: 1.2,
                        ),
                      ),
                      16.0.verticalSpace,

                      ///
                      Text(
                        'Media',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 18.0.sp,
                          height: 1.2,
                        ),
                      ),
                      4.0.verticalSpace,
                      MediaView(profile.medias),
                      16.0.verticalSpace,

                      Text(
                        'Reviews',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 18.0.sp,
                          height: 1.2,
                        ),
                      ),
                      4.0.verticalSpace,
                      ReviewView(profile.id),
                    ],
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
                child: CustomFilledButton(
                  text: profile.existingOrderId == null
                      ? 'Make a request'
                      : 'View current request',
                  onPressed: () =>
                      notifier.onRequest(context, profile.existingOrderId),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
