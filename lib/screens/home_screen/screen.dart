import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../utils/buttons.dart';
import '../../utils/text_fields.dart';
import 'components/home_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 132.0.h,
        foregroundColor: whiteText,
        backgroundColor: epicBlue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20.0.r),
          ),
        ),
        title: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                const CircleAvatar(
                  backgroundImage: AssetImage(Work4MeAssetsPath.profileImg),
                ),
                SizedBox(width: 8.0.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Hello, Welcome  🎉',
                        style: Work4MeTextStyle.caption1Regular
                            .copyWith(color: whiteText),
                      ),
                      Text(
                        'Deji-David',
                        style: Work4MeTextStyle.h6SemiBold
                            .copyWith(color: whiteText, fontSize: 18.sp),
                      ),
                    ],
                  ),
                ),
                SvgPicture.asset(Work4MeSvgAssets.bell),
              ],
            ),
            SizedBox(height: 24.0.h),
            CustomTextField(
              hintText: 'Search service',
              prefixIcon: SvgPicture.asset(Work4MeSvgAssets.search),
              suffixIcon: SvgPicture.asset(Work4MeSvgAssets.filter),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0).dg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Quick Requests',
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
                // mainAxisExtent: 120,
              ),
              children: <Widget>[
                HomeCard(
                  assetPath: Work4MeSvgAssets.laundry,
                  color: homeCardColor1,
                  text: 'Laundry',
                ),
                HomeCard(
                  assetPath: Work4MeSvgAssets.cleaning,
                  color: homeCardColor2,
                  text: 'Cleaning',
                ),
                HomeCard(
                  assetPath: Work4MeSvgAssets.movers,
                  color: homeCardColor3,
                  text: 'Movers',
                ),
                HomeCard(
                  assetPath: Work4MeSvgAssets.plumber,
                  color: homeCardColor4,
                  text: 'Plumber',
                ),
                HomeCard(
                  assetPath: Work4MeSvgAssets.pestControl,
                  color: homeCardColor5,
                  text: 'Pest Control',
                ),
                HomeCard(
                  assetPath: Work4MeSvgAssets.painting,
                  color: homeCardColor6,
                  text: 'Painting',
                ),
                HomeCard(
                  assetPath: Work4MeSvgAssets.repair,
                  color: homeCardColor7,
                  text: 'Repairs',
                ),
                HomeCard(
                  assetPath: Work4MeSvgAssets.more,
                  color: homeCardColor8,
                  text: 'More',
                ),
              ],
            ),
            SizedBox(height: 24.0.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Top Services',
                  style: Work4MeTextStyle.body2SemiBold,
                ),
                CustomTextButton(
                  text: 'See more',
                  onPressed: () {},
                ),
              ],
            ),
            SizedBox(height: 10.0.h),
            ListView.separated(
              itemCount: 5,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              separatorBuilder: (_, __) => SizedBox(height: 12.0.h),
              itemBuilder: (BuildContext context, int index) {
                return Container(
                  padding: EdgeInsets.all(12.0.sp),
                  height: 92.0.h,
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(24.0.r),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 92.w,
                        height: 92.h,
                        clipBehavior: Clip.hardEdge,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12.0).r,
                          image: const DecorationImage(
                            image: AssetImage(
                              Work4MeAssetsPath.makeupArtistNoRadius,
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      SizedBox(width: 12.0.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    'Glitz Makeup Studio',
                                    style: Work4MeTextStyle.body2SemiBold,
                                  ),
                                ),
                                SizedBox(width: 4.0.w),
                                SvgPicture.asset(Work4MeSvgAssets.heart)
                              ],
                            ),
                            Row(
                              children: <Widget>[
                                const Text('Starts from'),
                                SizedBox(width: 4.0.w),
                                Text(
                                  'N25,000',
                                  style:
                                      Work4MeTextStyle.caption2Regular.copyWith(
                                    color: epicBlue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              ],
                            ),
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 16.0.sp,
                                ),
                                SizedBox(width: 4.0.w),
                                Text(
                                  '4.7 (7.932 reviews)',
                                  style:
                                      Work4MeTextStyle.caption2Regular.copyWith(
                                    color: epicBlue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
