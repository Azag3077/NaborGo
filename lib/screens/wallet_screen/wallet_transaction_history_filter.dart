import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../utils/buttons.dart';
import '../../utils/text_fields.dart';

class WalletTransactionHistoryFilterScreen extends StatefulWidget {
  const WalletTransactionHistoryFilterScreen({super.key});

  @override
  State<WalletTransactionHistoryFilterScreen> createState() =>
      _WalletTransactionHistoryFilterScreenState();
}

class _WalletTransactionHistoryFilterScreenState
    extends State<WalletTransactionHistoryFilterScreen> {
  final selectTimeController = TextEditingController();
  final dateController = TextEditingController();
  String selectedTimePeriod = '';

  onTapFunction({required BuildContext context}) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate == null) return;
    dateController.text = DateFormat('dd MMM yyyy').format(pickedDate);
  }

  @override
  void dispose() {
    selectTimeController.dispose();
    dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Work4MeText.transactionHistory)),
      body: Padding(
        padding: EdgeInsets.all(20.0.sp),
        child: Column(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  //////////////////////////////////////////////////////////
                  /// SEARCH FIELD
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
                        onPressed: () {},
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
                  SizedBox(height: 24.0.h),
                  Text(
                    Work4MeText.timePeriod,
                    style: Work4MeTextStyle.caption1Regular.copyWith(
                      color: mithrilColor,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Divider(color: mithrilColor),
                  SizedBox(height: 20.h),
                  Text(
                    Work4MeText.selectTimePeriod,
                    style: Work4MeTextStyle.caption1Regular.copyWith(
                      color: blackText,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  CustomTextFormField(
                    controller: selectTimeController,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    radius: 12.0.r,
                    labelText: Work4MeText.selectTime,
                    hideLabelText: true,
                    itemData: FormFieldItemData(
                      title: Work4MeText.selectTimePeriod,
                      items: <String>[
                        Work4MeText.custom,
                        Work4MeText.thisWeek,
                        Work4MeText.thisMonth,
                        Work4MeText.lastThreeMonths,
                        Work4MeText.thisYear,
                      ],
                    ),
                    onChanged: (value) {
                      setState(() {
                        selectedTimePeriod = value;
                      });
                    },
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    child: SizedBox(
                      height:
                          selectedTimePeriod == Work4MeText.custom ? null : 0,
                      child: CustomTextFormField(
                        controller: dateController,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.datetime,
                        radius: 12.0.r,
                        labelText: Work4MeText.startDate,
                        canRequestFocus: false,
                        onTap: () => onTapFunction(context: context),
                        suffixIcon: Icon(
                          Icons.calendar_today_outlined,
                          size: 14.0.sp,
                        ),
                      ),
                    ),
                  ),
                  CustomChevronButton(),
                ],
              ),
            ),
            //////////////////////////////////////////////////////////
            /// FILTER BUTTON
            /////////////////////////////////////////////////////////
            CustomFilledButton(
              text: Work4MeText.filter,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class CustomChevronButton extends StatelessWidget {
  const CustomChevronButton({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      onPressed: () {},
      padding: EdgeInsets.symmetric(vertical: 12.0.h, horizontal: 12.0.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6.0.r),
        side: BorderSide(color: textFormFieldBorderColor),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('Start date'),
                Icon(
                  Icons.compare_arrows,
                  size: 18.0.sp,
                ),
                Text('Start date'),
              ],
            ),
          ),
          SizedBox(width: 16.0.w),
          Icon(
            Icons.calendar_today_outlined,
            size: 14.0.sp,
          ),
        ],
      ),
    );
  }
}
