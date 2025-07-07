import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/app_buttons.dart';
import '../../../components/text_fields.dart';
import '../../../data/enums.dart';
import '../../../utils/validators.dart';
import '../providers/vendor.dart';

class BankDetailsFormField extends ConsumerWidget {
  const BankDetailsFormField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vendorRegistrationProvider);
    final notifier = ref.read(vendorRegistrationProvider.notifier);

    return Scaffold(
      body: AutofillGroup(
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: 16.0.w,
            vertical: 24.0.h,
          ),
          children: <Widget>[
            ChevronButton(
              label: 'Bank Name',
              hintText: 'Select your bank',
              text: state.bank?.name,
              validator: Validator.validateName,
              onPressed: () => notifier.onBank(context),
            ),
            CustomTextFormField(
              label: 'Account Number',
              hintText: 'Enter account number',
              initialValue: state.accountNumber,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              keyboardType: TextInputType.number,
              onChanged: notifier.onAccountNumber,
              maxLength: 10,
            ),
            48.0.verticalSpace,
            AppButton.filled(
              onPressed: state.bank == null || state.accountNumber.length != 10
                  ? null
                  : () =>
                      notifier.createVendorRegister(context),
              padding: EdgeInsets.symmetric(vertical: 14.0.h),
              text: 'Continue',
            ),
          ],
        ),
      ),
    );
  }
}
