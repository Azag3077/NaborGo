import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../routers/app_routes.dart';
import '../../utils/text_fields.dart';
import 'components/inflow.dart';
import 'components/outflow.dart';

class WalletTransactionHistoryScreen extends StatefulWidget {
  const WalletTransactionHistoryScreen({super.key});

  @override
  State<WalletTransactionHistoryScreen> createState() => _WalletTransactionHistoryScreenState();
}

class _WalletTransactionHistoryScreenState extends State<WalletTransactionHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: true,
        title: Text(Work4MeText.transactionHistory, style: Work4MeTextStyle.caption1Regular.copyWith(color: blackText, fontSize: 18.sp, fontWeight: FontWeight.w500),),
      ),
      body: Padding(
        padding: EdgeInsets.only(left: 20.sp, right: 20.sp, top: 20.sp),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //////////////////////////////////////////////////////////
              /// WALLET BALANCE
              /////////////////////////////////////////////////////////
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      hintText: Work4MeText.search,
                      prefixIcon: SvgPicture.asset(Work4MeSvgAssets.search),
                    ),
                  ),
                  SizedBox(width: 5.w,),
                  Container(
                    height: 42.h,
                    width: 42.w,
                    decoration: BoxDecoration(
                      color: epicBlue,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: GestureDetector(
                      onTap: () {
                        pushNamed(context, AppRoutes.walletTransactionHistoryFilter.routeName);
                      },
                      child: Icon(Icons.filter_list_outlined, color: whiteText,),),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              SizedBox(height: 20.h),

              //////////////////////////////////////////////////////////
              /// TRANSACTION HISTORY
              /////////////////////////////////////////////////////////
              //************* INFLOW ******************/
              const InflowWidget(),
              SizedBox(height: 20.h),
              //*************** OUTFLOW  *************/
              const OutflowWidget(),
              SizedBox(height: 20.h),
              //************* INFLOW  **************/
              const InflowWidget(),
              SizedBox(height: 20.h),
              //************* OUTFLOW **************/
              const OutflowWidget(),
              SizedBox(height: 20.h),
              //************* INFLOW **************/
              const InflowWidget(),
              SizedBox(height: 20.h),
              //************* OUTFLOW **************/
              const OutflowWidget(),
              SizedBox(height: 20.h),
              //************* OUTFLOW **************/
              const OutflowWidget(),
              SizedBox(height: 20.h),
              //************* INFLOW **************/
              const InflowWidget(),
              SizedBox(height: 20.h),
              //************* INFLOW **************/
              const InflowWidget(),
              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }
}
