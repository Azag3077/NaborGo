import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_bar.dart';
import '../../components/buttons.dart';
import '../../components/text_fields.dart';
import '../../constants/text_constants.dart';
import '../../utils/validators.dart';
import 'bank_account_details_provider.dart';

class BankAccountDetailsScreen extends ConsumerWidget {
  const BankAccountDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bankAccountDetailsNotifierProvider);
    final notifier = ref.watch(bankAccountDetailsNotifierProvider.notifier);

    return Scaffold(
      appBar: const CustomAppBar(
        title: Work4MeText.bankAccountDetails,
        subtitle: Work4MeText.bankAccountDetailsSub,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0.sp),
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: notifier.formKey,
                  child: Column(
                    children: <Widget>[
                      CustomTextFormField(
                        labelText: Work4MeText.bvn,
                        controller: notifier.bvnController,
                        keyboardType: TextInputType.number,
                        maxLength: 11,
                        validator: Validator.bvn,
                      ),
                      CustomTextFormField(
                        labelText: Work4MeText.accountNumber,
                        controller: notifier.accountNumberController,
                        keyboardType: TextInputType.number,
                        maxLength: 10,
                        validator: Validator.accountNumber,
                      ),
                      CustomTextFormField(
                        labelText: Work4MeText.accountName,
                        controller: notifier.accountNameController,
                        keyboardType: TextInputType.name,
                        validator: Validator.validateName,
                      ),
                      ChevronButton(
                        hintText: Work4MeText.bankName,
                        text: state.bankName,
                        validator: Validator.amount,
                        onPressed: () => notifier.onBankName(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            CustomFilledButton(
              text: Work4MeText.save,
              onPressed: () => notifier.onSave(context),
            )
          ],
        ),
      ),
    );
  }
}
