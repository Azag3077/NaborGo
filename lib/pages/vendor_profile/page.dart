import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../components/buttons.dart';
import '../../components/error_widget.dart';
import '../../components/place_holders.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../data/models/vendor_service.dart';
import 'components/media_view.dart';
import 'components/review_view.dart';
import 'providers/vendor_profile_provider.dart';

class VendorProfilePage extends ConsumerWidget {
  const VendorProfilePage({super.key});

  static const routeName = 'vendor-profile';

  Widget _titleText(
    String text, {
    double? botPad,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: botPad ?? 16.0.h),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 18.0.sp,
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildDecoratedView({
    required String title,
    required Widget child,
  }) {
    return SliverToBoxAdapter(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 16.0.w,
          vertical: 16.0.h,
        ),
        margin: EdgeInsets.only(bottom: 24.0.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.0.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _titleText(title),
            child,
          ],
        ),
      ),
    );
  }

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
        data: (service) {
          return Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.0.w,
                    vertical: 8.0.h,
                  ),
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12.0),
                      child: ImageLoader(
                        service.vendor.user.photoFileUri,
                        height: 180.0.h,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    8.0.verticalSpace,
                    Text(
                      service.name,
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
                      service.description,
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
                    MediaView(service.medias),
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
                    ReviewView(service.id),
                  ],
                ),
              ),
              // Expanded(
              //   child: RefreshIndicator.adaptive(
              //     onRefresh: () async {},
              //     child: CustomScrollView(
              //       slivers: <Widget>[
              //         SliverAppBar(
              //           pinned: true,
              //           floating: false,
              //           expandedHeight: 282.0.h,
              //           bottom: PreferredSize(
              //             preferredSize: Size.zero,
              //             child: Container(
              //               height: 16.0.h,
              //               decoration: BoxDecoration(
              //                 color: Colors.white,
              //                 borderRadius: BorderRadius.vertical(
              //                   top: Radius.circular(16.0.r),
              //                 ),
              //               ),
              //             ),
              //           ),
              //           flexibleSpace: LayoutBuilder(
              //             builder: (context, constraints) {
              //               final collapseRatio =
              //                   (constraints.maxHeight - kToolbarHeight) /
              //                       (282.0.h - kToolbarHeight);
              //
              //               return FlexibleSpaceBar(
              //                 title: Opacity(
              //                   opacity: collapseRatio < 0.5 ? 1.0 : 0.0,
              //                   child: Padding(
              //                     padding: EdgeInsets.only(bottom: 7.0.h),
              //                     child: Text(service.name),
              //                   ),
              //                 ),
              //                 background: GestureDetector(
              //                   onTap: () => notifier.onTapImage(
              //                       context, service.vendor.user.photoFileUri),
              //                   child: Hero(
              //                     tag: service.vendor.user.photoFileUri,
              //                     child: ImageLoader(
              //                       service.vendor.user.photoFileUri,
              //                       fit: BoxFit.cover,
              //                     ),
              //                   ),
              //                 ),
              //               );
              //             },
              //           ),
              //         ),
              //         SliverToBoxAdapter(
              //           child: Container(
              //             padding: EdgeInsets.symmetric(horizontal: 16.0.w),
              //             decoration: BoxDecoration(
              //               color: Colors.white,
              //               borderRadius: BorderRadius.vertical(
              //                 bottom: Radius.circular(16.0.r),
              //               ),
              //             ),
              //             child: Column(
              //               crossAxisAlignment: CrossAxisAlignment.start,
              //               children: <Widget>[
              //                 Row(
              //                   children: <Widget>[
              //                     Expanded(
              //                       child: Column(
              //                         spacing: 4.0.h,
              //                         crossAxisAlignment:
              //                             CrossAxisAlignment.start,
              //                         children: <Widget>[
              //                           _titleText(service.name, botPad: 0),
              //                           Row(
              //                             spacing: 6.0.w,
              //                             children: <Widget>[
              //                               Text(
              //                                 'Make up artist',
              //                                 style: TextStyle(
              //                                   fontWeight: FontWeight.w400,
              //                                   fontSize: 12.0,
              //                                   color: epicBlue,
              //                                 ),
              //                               ),
              //                               Icon(
              //                                 Icons.stars_rounded,
              //                                 color: epicBlue,
              //                                 size: 20.0.sp,
              //                               ),
              //                             ],
              //                           ),
              //                         ],
              //                       ),
              //                     ),
              //                     IconButton(
              //                       onPressed: () =>
              //                           notifier.onContact(context),
              //                       style: IconButton.styleFrom(
              //                         backgroundColor: placeboBlueColor,
              //                         minimumSize: Size.zero,
              //                         padding: EdgeInsets.all(8.0.sp),
              //                       ),
              //                       padding: EdgeInsets.all(12.0.sp),
              //                       icon:
              //                           SvgPicture.asset(Work4MeSvgAssets.call),
              //                     ),
              //                     IconButton(
              //                       onPressed: () =>
              //                           notifier.onChat(context, service.id),
              //                       padding: EdgeInsets.all(12.0.sp),
              //                       style: IconButton.styleFrom(
              //                         backgroundColor: placeboBlueColor,
              //                         minimumSize: Size.zero,
              //                         padding: EdgeInsets.all(8.0.sp),
              //                       ),
              //                       icon:
              //                           SvgPicture.asset(Work4MeSvgAssets.chat),
              //                     ),
              //                   ],
              //                 ),
              //                 8.0.verticalSpace,
              //                 Row(
              //                   children: <Widget>[
              //                     Expanded(
              //                       child: Row(
              //                         spacing: 4.0.w,
              //                         children: <Widget>[
              //                           Icon(
              //                             Icons.location_on_rounded,
              //                             color: epicBlue,
              //                             size: 18.0.sp,
              //                           ),
              //                           Text(
              //                             r'Idi-Ishin, Mokola, Ibadan',
              //                             style: TextStyle(
              //                               fontSize: 12.0.sp,
              //                               fontWeight: FontWeight.w400,
              //                               color: const Color(0xFF9CA4AB),
              //                             ),
              //                           ),
              //                         ],
              //                       ),
              //                     ),
              //                     Icon(
              //                       Icons.star,
              //                       color: starColor,
              //                       size: 20.0.sp,
              //                     ),
              //                     Text(
              //                       '5.0 (322 reviews)',
              //                       style: TextStyle(
              //                         fontSize: 12.0.sp,
              //                         fontWeight: FontWeight.w500,
              //                         color: const Color(0xFF101010),
              //                       ),
              //                     ),
              //                   ],
              //                 ),
              //                 8.0.verticalSpace,
              //                 _titleText('About us', botPad: 8.0.h),
              //                 Text(
              //                   service.description,
              //                   style: Work4MeTextStyle.caption2Medium.copyWith(
              //                     height: 1.6,
              //                     wordSpacing: 1,
              //                   ),
              //                 ),
              //                 16.0.verticalSpace,
              //
              //                 ///
              //                 InkWell(
              //                   onTap: () {},
              //                   child: Row(
              //                     mainAxisAlignment:
              //                         MainAxisAlignment.spaceBetween,
              //                     children: <Widget>[
              //                       const Text(
              //                         'Location',
              //                         style: TextStyle(
              //                           fontWeight: FontWeight.w500,
              //                         ),
              //                       ),
              //                       Text(
              //                         'Open Map',
              //                         style: TextStyle(
              //                           fontWeight: FontWeight.w500,
              //                           fontSize: 12.0,
              //                           color: epicBlue,
              //                         ),
              //                       ),
              //                     ],
              //                   ),
              //                 ),
              //                 16.0.verticalSpace,
              //                 Container(
              //                   padding: EdgeInsets.all(8.0.sp),
              //                   decoration: BoxDecoration(
              //                     color: const Color(0xFFFEFEFE),
              //                     borderRadius: BorderRadius.circular(15.0),
              //                     border: Border.all(
              //                       color: const Color(0xFFF3F3F3),
              //                     ),
              //                   ),
              //                   child: Column(
              //                     spacing: 16.0.h,
              //                     crossAxisAlignment: CrossAxisAlignment.start,
              //                     children: <Widget>[
              //                       ImageLoader(
              //                         Work4MeAssetsPath.johnDoe,
              //                         width: double.infinity,
              //                         height: 140.0.sp,
              //                         fit: BoxFit.cover,
              //                         clipBehavior: Clip.hardEdge,
              //                         decoration: BoxDecoration(
              //                           borderRadius:
              //                               BorderRadius.circular(12.0.r),
              //                         ),
              //                       ),
              //                       Row(
              //                         spacing: 4.0.w,
              //                         children: <Widget>[
              //                           Icon(
              //                             Icons.location_pin,
              //                             color: epicBlue,
              //                             size: 18.0.sp,
              //                           ),
              //                           Text(
              //                             r'Idi-Ishin, Mokola, Ibadan',
              //                             style: TextStyle(
              //                               fontSize: 12.0.sp,
              //                               fontWeight: FontWeight.w400,
              //                               color: const Color(0xFF9CA4AB),
              //                             ),
              //                           ),
              //                         ],
              //                       ),
              //                     ],
              //                   ),
              //                 ),
              //                 16.0.verticalSpace,
              //               ],
              //             ),
              //           ),
              //         ),
              //         SliverToBoxAdapter(child: 24.0.verticalSpace),
              //         _buildDecoratedView(
              //           title: 'Media',
              //           child: MediaView(service.medias),
              //         ),
              //         _buildDecoratedView(
              //           title: 'Reviews',
              //           child: ReviewView(service.id),
              //         ),
              //       ],
              //     ),
              //   ),
              // ),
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
                  text: 'Make a request',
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
