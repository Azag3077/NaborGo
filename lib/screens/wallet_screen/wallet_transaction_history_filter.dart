import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../utils/text_fields.dart';
import '../bookings_screen/components/bookings_button.dart';
import 'components/time_period_modal.dart';

class WalletTransactionHistoryFilterScreen extends StatefulWidget {
  const WalletTransactionHistoryFilterScreen({super.key});

  @override
  State<WalletTransactionHistoryFilterScreen> createState() =>
      _WalletTransactionHistoryFilterScreenState();
}

class _WalletTransactionHistoryFilterScreenState
    extends State<WalletTransactionHistoryFilterScreen> {
    final selectTimeController = TextEditingController();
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
              /// SEARCH FIELD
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
                    child: Icon(Icons.filter_list_outlined, color: whiteText,),
                  ),
                ],
              ),
              SizedBox(height: 30.h),
              Text(Work4MeText.timePeriod, style: Work4MeTextStyle.caption1Regular.copyWith(color: mithrilColor, fontSize: 16.sp, fontWeight: FontWeight.w400),),
              Divider(color: mithrilColor,),
              SizedBox(height: 20.h,),
              Text(Work4MeText.selectTimePeriod, style: Work4MeTextStyle.caption1Regular.copyWith(color: blackText, fontSize: 16.sp, fontWeight: FontWeight.w400),),
              SizedBox(height: 5.h,),
              CustomTextFormField(
                // hintText: 'Select time',
                controller: selectTimeController,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                labelText: Work4MeText.selectTime,
                suffixIcon: GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: whiteText,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(30.r),
                        ),
                      ),
                      builder: (BuildContext context) {
                        return TimePeriodModalSheet(controller: selectTimeController);
                      }
                    );
                  },
                  child: Icon(Icons.keyboard_arrow_down_outlined, size: 30.sp, color: mithrilColor,)),
              ),
              SizedBox(height: 280.h,),
              //////////////////////////////////////////////////////////
              /// FILTER BUTTON
              /////////////////////////////////////////////////////////
              BookingsFilledButton(
                text: Work4MeText.filter,
                backgroundColor: epicBlue,
                side: BorderSide(color: epicBlue),
                color: whiteText,
                fontSize: 18.sp,
                onPressed: () {},
              ),
              
            ],
          ),
        ),
      ),
    );
  }
}
