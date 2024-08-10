import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import 'components/price_breakdown_tab.dart';

class OrderDetailsPageScreen extends StatefulWidget {
  const OrderDetailsPageScreen({super.key});

  @override
  State<OrderDetailsPageScreen> createState() => _OrderDetailsPageScreenState();
}

class _OrderDetailsPageScreenState extends State<OrderDetailsPageScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: Padding(
            padding: EdgeInsets.only(left: 10.sp),
            child: Image.asset(Work4MeAssetsPath.launcherIcon),
          ),
          title: Text(Work4MeText.myBookings, style: Work4MeTextStyle.h6SemiBold.copyWith(color: blackText),),
        ),
        body: Padding(
          padding: EdgeInsets.only(left: 20.sp, right: 20.sp, top: 20.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //////////////////////////////////////////////////////////
              /// ORDER DETAILS PAGE
              /////////////////////////////////////////////////////////
              Container(
                height: 198.0.h,
                clipBehavior: Clip.hardEdge,
                decoration: const BoxDecoration(
                  image: DecorationImage(image: AssetImage(Work4MeAssetsPath.makeupArtist), fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(height: 20.0.h),
              TabBar(
                labelColor: epicBlue,
                indicatorColor: epicBlue,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                unselectedLabelColor: unselectedLabelColor,
                labelStyle: Work4MeTextStyle.caption2Medium.copyWith(fontSize: 14.sp),
                tabs: [
                  Tab(child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15.sp),
                    child:const Text(Work4MeText.priceBreakdown),
                  ),),
                  Tab(child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 25.sp),
                    child:const Text(Work4MeText.review),
                  ),),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    const PriceBreakdownTab(),
                    Padding(
                      padding: EdgeInsets.only(top: 8.sp),
                      child:const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hey'),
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
    );
  }
}


