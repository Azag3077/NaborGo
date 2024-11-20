import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../components/buttons.dart';
import '../../../../components/error_widget.dart';
import '../../../../components/text_fields.dart';
import '../../../../constants/asset_path.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/text_constants.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../../models/review.dart';
import '../../../../models/service.dart';
import '../../../../routers/app_routes.dart';
import '../../../../utils/providers.dart';
import '../../components/home_card.dart';
import '../../components/home_service_card.dart';
import 'provider.dart';

class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Dummy data
    const about =
        'Glitz Make Up Studio is a lorem ipsum text that goes for long. '
        'Glitz Make Up Studio is a lorem ipsum text that goes for long. '
        'Glitz Make Up Studio is a lorem ipsum text that goes for long. '
        '\n\nAddress: Glitz Make Up Studio is a lorem ipsum text that.';

    final reviews = List.generate(
      5,
      (index) => Review(
        id: 'Review-$index',
        userId: 'userId',
        fullname: 'Armen Sargsyan',
        comment:
            'Great job done. Great job done. Great job done. Great job done. Great job done. Great job done. Great job done. Great job done.',
        rating: 4,
      ),
    );

    final services = List.generate(
      3,
      (index) => [
        Service(
          id: 'service1-$index',
          userId: 'userId1-$index',
          imageUrl: Work4MeAssetsPath.order,
          title: 'Glitz Makeup Studio',
          about: about,
          price: 25000,
          averageRating: 4.7,
          reviewCount: 7932,
          reviews: reviews,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        Service(
          id: 'service2-$index',
          userId: 'userId2-$index',
          imageUrl: Work4MeAssetsPath.thePainter,
          title: 'Akeem d Painter',
          about: about,
          price: 32000,
          averageRating: 4.9,
          reviewCount: 332,
          reviews: reviews,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      ],
    ).expand((element) => element);

    final userProfile = ref.watch(userProfileProvider)!;
    final username = '${userProfile.firstName}-${userProfile.lastName}';

    final stateAsyncValue = ref.watch(customerHomeFutureProvider);
    final notifier = ref.read(customerHomeFutureProvider.notifier);

    return Scaffold(
      appBar: stateAsyncValue.hasValue
          ? AppBar(
              toolbarHeight: 132.0.h,
              surfaceTintColor: Colors.transparent,
              title: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: Colors.grey.shade300,
                              spreadRadius: 1.0,
                              blurRadius: 2.0,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: const CircleAvatar(
                          backgroundImage:
                              AssetImage(Work4MeAssetsPath.profileImg),
                        ),
                      ),
                      SizedBox(width: 8.0.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              Work4MeText.homeWelcome,
                              style: Work4MeTextStyle.caption1Regular,
                            ),
                            Text(
                              username,
                              style: Work4MeTextStyle.h6SemiBold
                                  .copyWith(fontSize: 18.sp),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: SvgPicture.asset(Work4MeSvgAssets.bell),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.0.h),
                  CustomTextField(
                    hintText: Work4MeText.searchService,
                    prefixIcon: SvgPicture.asset(Work4MeSvgAssets.search),
                    suffixIcon: SvgPicture.asset(Work4MeSvgAssets.filter),
                    canRequestFocus: false,
                    onTap: () => pushNamed(context, AppRoutes.search.routeName),
                  ),
                ],
              ),
            )
          : null,
      body: stateAsyncValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) {
          return FutureErrorWidget(
            error: error,
            stackTrace: stackTrace,
            actionCallback: () => ref.refresh(customerHomeFutureProvider),
          );
        },
        data: (state) {
          final list = state.quickServices.services;
          const max = 8;
          final len = list.length;
          final end = len == max ? max : math.min(max - 1, len);
          final sublist = list.sublist(0, end);

          final showMoreButton = len > max;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0).dg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  Work4MeText.quickRequests,
                  style: Work4MeTextStyle.body2SemiBold,
                ),
                SizedBox(height: 8.0.h),
                GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 16.0.w,
                    mainAxisSpacing: 8.h,
                    childAspectRatio: 0.7,
                  ),
                  // children: <Widget>[
                  //   HomeCard(
                  //     assetPath: Work4MeSvgAssets.laundry,
                  //     color: serviceColor1,
                  //     text: 'Electrician', // Work4MeText.service1,
                  //   ),
                  //   HomeCard(
                  //     assetPath: Work4MeSvgAssets.cleaning,
                  //     color: serviceColor2,
                  //     text: 'Furniture', // Work4MeText.service2,
                  //   ),
                  //   HomeCard(
                  //     assetPath: Work4MeSvgAssets.movers,
                  //     color: serviceColor3,
                  //     text: 'Carpenter2', // Work4MeText.service3,
                  //   ),
                  //   // HomeCard(
                  //   //   assetPath: Work4MeSvgAssets.plumber,
                  //   //   color: serviceColor4,
                  //   //   text: Work4MeText.service4,
                  //   // ),
                  //   // HomeCard(
                  //   //   assetPath: Work4MeSvgAssets.pestControl,
                  //   //   color: serviceColor5,
                  //   //   text: Work4MeText.service5,
                  //   // ),
                  //   // HomeCard(
                  //   //   assetPath: Work4MeSvgAssets.painting,
                  //   //   color: serviceColor6,
                  //   //   text: Work4MeText.service6,
                  //   // ),
                  //   // HomeCard(
                  //   //   assetPath: Work4MeSvgAssets.repair,
                  //   //   color: serviceColor7,
                  //   //   text: Work4MeText.service7,
                  //   // ),
                  //   // HomeCard(
                  //   //   assetPath: Work4MeSvgAssets.more,
                  //   //   color: serviceColor8,
                  //   //   text: Work4MeText.service8,
                  //   // ),
                  // ],
                  children: <Widget>[
                    ...sublist.map(
                      (service) => QuickRequestCard(
                        key: ValueKey<int>(service.id),
                        id: service.id,
                        iconUrl: service.iconUrl,
                        color: service.iconBgColor,
                        text: service.name,
                        onPressed: () =>
                            notifier.onQuickRequest(context, service.id),
                      ),
                    ),
                    if (showMoreButton)
                      QuickRequestCard(
                        key: const ValueKey<int>(-1),
                        iconUrl: Work4MeSvgAssets.more,
                        color: serviceColor8,
                        text: Work4MeText.service8,
                        onPressed: () => notifier.onMoreQuickRequest(context),
                      ),
                  ],
                ),
                SizedBox(height: 24.0.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      Work4MeText.topServices,
                      style: Work4MeTextStyle.body2SemiBold,
                    ),
                    CustomTextButton(
                      text: Work4MeText.seeMore,
                      onPressed: () {},
                    ),
                  ],
                ),
                SizedBox(height: 10.0.h),
                ListView.separated(
                  itemCount: services.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  separatorBuilder: (_, __) => SizedBox(height: 12.0.h),
                  itemBuilder: (BuildContext context, int index) {
                    final service = services.elementAt(index);
                    return HomeServiceCard(
                      service: service,
                      onPressed: () => pushNamed(
                        context,
                        AppRoutes.vendorProfile.routeName,
                        arguments: service,
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
