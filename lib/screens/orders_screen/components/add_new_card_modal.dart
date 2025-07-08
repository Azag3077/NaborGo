import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/text_fields.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
import 'bookings_button.dart';

class AddNewCardModalSheet extends StatefulWidget {
  const AddNewCardModalSheet({
    super.key,
  });

  @override
  State<AddNewCardModalSheet> createState() => _AddNewCardModalSheetState();
}

class _AddNewCardModalSheetState extends State<AddNewCardModalSheet> {
  bool _isSecurePassword = true;
  final cardNumberController = TextEditingController();
  final cardHoldersNameController = TextEditingController();
  final monthValidityController = TextEditingController();
  final yearValidityController = TextEditingController();
  final cvvController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 555.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: whiteText,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(20.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Container(
                height: 24.h,
                width: 24.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: blackText, width: 2.w, style: BorderStyle.solid),
                ),
                child: Icon(
                  Icons.close,
                  color: blackText,
                ),
              ),
            ),

            SizedBox(height: 20.sp),

            Text(
              Work4MeText.addNewCard,
              style: Work4MeTextStyle.caption1Regular.copyWith(
                  color: blackText,
                  fontSize: 24.spMin,
                  fontWeight: FontWeight.w500),
            ),

            SizedBox(
              height: 40.sp,
            ),

            //////////////////////////////////////////////////////////
            /// ADD NEW CARD FIELDS
            //////////////////////////////////////////////////////////
            CustomTextFormField(
              hintText: Work4MeText.cardDetails,
              controller: cardNumberController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              labelText: Work4MeText.cardNumber,
            ),
            CustomTextFormField(
              hintText: Work4MeText.johnDoe,
              controller: cardHoldersNameController,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              labelText: Work4MeText.cardHoldersName,
            ),
            CustomTextFormField(
              hintText: Work4MeText.dryCleaning,
              controller: monthValidityController,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              labelText: Work4MeText.monthValidity,
              suffixIcon: Icon(
                Icons.keyboard_arrow_down_outlined,
                size: 30.sp,
                color: mithrilColor,
              ),
            ),
            CustomTextFormField(
              hintText: Work4MeText.dryCleaning,
              controller: yearValidityController,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              labelText: Work4MeText.yearValidity,
              suffixIcon: Icon(
                Icons.keyboard_arrow_down_outlined,
                size: 30.sp,
                color: mithrilColor,
              ),
            ),
            CustomTextFormField(
              obscureText: _isSecurePassword,
              hintText: Work4MeText.oneToThree,
              controller: cvvController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              labelText: Work4MeText.cvv,
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _isSecurePassword = !_isSecurePassword;
                  });
                },
                icon: _isSecurePassword
                    ? SvgPicture.asset(Work4MeSvgAssets.eyeSlash)
                    : SvgPicture.asset(Work4MeSvgAssets.eye),
              ),
            ),
            SizedBox(height: 20.h),
            //////////////////////////////////////////////////////////
            /// CONFIRM PRICE BUTTON
            /////////////////////////////////////////////////////////
            OrdersFilledButton(
              text: Work4MeText.addCard,
              backgroundColor: epicBlue,
              side: BorderSide(color: epicBlue),
              color: whiteText,
              fontSize: 18.spMin,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
