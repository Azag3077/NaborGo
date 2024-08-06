import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../core/extensions/num.dart';
import '../../models/service.dart';
import '../../routers/app_routes.dart';
import '../../components/buttons.dart';
import '../../components/dailer.dart';
import 'components/about_me_tab.dart';
import 'components/bottom_sheet.dart';
import 'components/media_tab.dart';
import 'components/reviews_tab.dart';

class VendorProfilePage extends StatelessWidget {
  const VendorProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = ModalRoute.of(context)!.settings.arguments as Service;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(Work4MeText.profile),
        ),
        body: Column(
          children: <Widget>[
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0.sp),
                child: Column(
                  children: <Widget>[
                    _buildProfileInfoLayout(service),
                    SizedBox(height: 8.0.h),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: TabBar(
                            labelColor: epicBlue,
                            indicatorColor: epicBlue,
                            isScrollable: true,
                            tabAlignment: TabAlignment.start,
                            unselectedLabelColor: unselectedLabelColor,
                            labelStyle: Work4MeTextStyle.caption2Medium
                                .copyWith(fontSize: 14.sp),
                            tabs: const <Tab>[
                              Tab(text: Work4MeText.aboutMe),
                              Tab(text: Work4MeText.media),
                              Tab(text: Work4MeText.reviews),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _onContact(context),
                          style: IconButton.styleFrom(
                            backgroundColor: placeboBlueColor,
                          ),
                          icon: SvgPicture.asset(Work4MeSvgAssets.call),
                        ),
                        IconButton(
                          onPressed: () => _onChat(context, service.userId),
                          style: IconButton.styleFrom(
                            backgroundColor: placeboBlueColor,
                          ),
                          icon: SvgPicture.asset(Work4MeSvgAssets.chat),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.0.h),
                    Expanded(
                      child: TabBarView(
                        children: <Widget>[
                          AboutMeTab(about: service.about),
                          const MediaTab(),
                          ReviewsTab(reviews: service.reviews),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _buildBaseButtons(
              onContact: () => _onContact(context),
              onRequest: () => _onRequest(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileInfoLayout(Service service) {
    return ColoredBox(
      color: cardColor,
      child: Column(
        children: <Widget>[
          Container(
            height: 198.0.h,
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(service.imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(12.0.sp),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        service.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Work4MeTextStyle.body2SemiBold
                            .copyWith(height: 1.2),
                      ),
                    ),
                    SizedBox(width: 4.0.w),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: 18.0.sp,
                        ),
                        SizedBox(width: 6.0.w),
                        Text(
                          '${service.averageRating} '
                          '(${service.reviewCount.delimitate()} '
                          'review${service.reviewCount > 1 ? 's' : ''})',
                          style: Work4MeTextStyle.body2SemiBold.copyWith(
                            fontSize: 13.sp,
                          ),
                        )
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 8.0.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          Work4MeText.startsFrom,
                          style: Work4MeTextStyle.caption2Medium,
                        ),
                        SizedBox(width: 4.0.w),
                        Text(
                          service.price.toPrice(),
                          style: Work4MeTextStyle.caption2Regular.copyWith(
                            color: epicBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.0.w,
                        vertical: 2.0.h,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4.0),
                        color: greenColorPrimary,
                      ),
                      child: Text(
                        'Available',
                        style: Work4MeTextStyle.caption2Regular.copyWith(
                          color: greenColor1,
                          fontSize: 10.sp,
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

  Widget _buildBaseButtons({
    required VoidCallback onContact,
    required VoidCallback onRequest,
  }) {
    return Container(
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
      child: Row(
        children: <Widget>[
          Expanded(
            child: CustomOutlinedButton(
              text: Work4MeText.contact,
              onPressed: onContact,
            ),
          ),
          SizedBox(width: 16.0.w),
          Expanded(
            child: CustomOutlinedButton(
              text: Work4MeText.request,
              onPressed: onRequest,
            ),
          ),
        ],
      ),
    );
  }

  void _onChat(BuildContext context, String userId) =>
      pushNamed(context, AppRoutes.chat.routeName, arguments: userId);

  void _onContact(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return ContactBottomSheet(
          onInAppCall: () {},
          onDialNumber: () => dialContact('123456789'),
        );
      },
    );
  }

  void _onRequest(BuildContext context) {}
}
