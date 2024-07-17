import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../routers/app_routes.dart';
import '../../utils/text_fields.dart';
import 'components/inflow.dart';
import 'components/outflow.dart';

class WalletTransactionHistoryScreen extends StatefulWidget {
  const WalletTransactionHistoryScreen({super.key});

  @override
  State<WalletTransactionHistoryScreen> createState() =>
      _WalletTransactionHistoryScreenState();
}

class _WalletTransactionHistoryScreenState
    extends State<WalletTransactionHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Work4MeText.transactionHistory)),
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
                children: <Widget>[
                  Expanded(
                    child: CustomTextField(
                      hintText: Work4MeText.search,
                      prefixIcon: SvgPicture.asset(
                        Work4MeSvgAssets.search,
                        colorFilter: ColorFilter.mode(
                          textFieldBorderColor,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  IconButton(
                    onPressed: () {
                      pushNamed(context,
                          AppRoutes.walletTransactionHistoryFilter.routeName);
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: epicBlue,
                      foregroundColor: whiteText,
                      minimumSize: Size(46.w, 40.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0.r),
                      ),
                    ),
                    icon: const Icon(Icons.filter_list_outlined),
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
