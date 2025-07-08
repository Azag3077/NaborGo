import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import 'components/price_breakdown_tab.dart';
import 'components/review_tab.dart';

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
          automaticallyImplyLeading: false,
          title: Text(
            Work4MeText.myOrders,
            style: Work4MeTextStyle.h6SemiBold.copyWith(color: blackText),
          ),
        ),
        body: Padding(
          padding: EdgeInsets.only(left: 20.sp, right: 20.sp),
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
                  image: DecorationImage(
                    image: AssetImage(Work4MeAssetsPath.order),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Container(
                // height: 70.h,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  color: iconButtonBgColor,
                ),
                child: Padding(
                  padding: EdgeInsets.all(10.sp),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            Work4MeText.johnDoe,
                            style: Work4MeTextStyle.h6SemiBold.copyWith(
                                color: blackText,
                                fontSize: 16.spMin,
                                fontWeight: FontWeight.bold),
                          ),
                          Text(
                            Work4MeText.orderDate,
                            style: Work4MeTextStyle.caption1Regular.copyWith(
                                color: blackText,
                                fontSize: 12.spMin,
                                fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      SizedBox(height: 5.h),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: Work4MeText.amount1,
                              style: Work4MeTextStyle.caption1Regular.copyWith(
                                  color: caption1Regular,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13.spMin),
                            ),
                            TextSpan(
                              text: Work4MeText.twentyFiveThousand,
                              style: Work4MeTextStyle.caption1Regular.copyWith(
                                  color: epicBlue,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.spMin),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 15.0.h),

              //////////////////////////////////////////////////////////
              /// TAB BAR VIEW
              /////////////////////////////////////////////////////////
              TabBar(
                labelColor: epicBlue,
                indicatorColor: epicBlue,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                unselectedLabelColor: unselectedLabelColor,
                labelStyle:
                    Work4MeTextStyle.caption2Medium.copyWith(fontSize: 14.spMin),
                tabs: [
                  Tab(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15.sp),
                      child: const Text(Work4MeText.priceBreakdown),
                    ),
                  ),
                  Tab(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25.sp),
                      child: const Text(Work4MeText.review),
                    ),
                  ),
                ],
              ),
              const Expanded(
                child: TabBarView(
                  children: [
                    PriceBreakdownTab(),
                    ReviewTab(),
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
