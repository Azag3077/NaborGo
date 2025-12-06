import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/spinner.dart';
import '../../../../components/text.dart';
import '../../../../components/text_fields.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/animation.dart';
import '../../../../data/models/bank.dart';
import '../../../../data/network/api_services/user.dart';
import '../../../../routers/app_routes.dart';
import '../../../../utils/providers.dart';
import '../../../../utils/snack_bar.dart';
import '../../../../utils/validators.dart';
import '../step2_id_document/page.dart';

final _bankStateProvider = StateProvider.autoDispose<Bank?>((_) => null);
final _accountNumberStateProvider =
    StateProvider.autoDispose<String>((_) => '');

class CustomerVerificationStep1BankDetailsPage extends ConsumerWidget {
  const CustomerVerificationStep1BankDetailsPage({super.key});

  static const routeName = 'customer-verification-step1-bank';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bank = ref.watch(_bankStateProvider);
    final accountNumber = ref.watch(_accountNumberStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Step 1 of 4',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6B7280),
                          letterSpacing: 0.3,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Bank Account',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1F2937),
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 48.w,
                  height: 48.h,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF066DD1),
                        Color(0xFF0B5AB8),
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF066DD1).withOpacity(0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '25%',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Stack(
              children: [
                Container(
                  height: 8.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: 0.25,
                  child: Container(
                    height: 8.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF066DD1),
                          Color(0xFF0B5AB8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        toolbarHeight: 90.h,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1.h),
          child: Container(
            height: 1.h,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.08),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 18.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
          24.0.verticalSpace,
          Text(
            'Where you\'ll receive your payments',
            style: TextStyle(
              color: const Color(0xFF8D8A90),
              fontSize: 14.0.spMin,
              height: 1.6,
            ),
          ),
          24.0.verticalSpace,
            ChevronButton(
              label: 'Bank Name',
              hintText: 'Select your bank',
              text: bank?.name,
              validator: Validator.validateName,
              onPressed: () => _onSelectBank(context, ref),
            ),
            CustomTextFormField(
              label: 'Account Number',
              hintText: 'Enter 10-digit account number',
              initialValue: accountNumber,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              keyboardType: TextInputType.number,
              onChanged: (value) =>
                  ref.read(_accountNumberStateProvider.notifier).state = value,
              maxLength: 10,
            ),
          48.0.verticalSpace,
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6.0.r),
              boxShadow: [
                BoxShadow(
                  color: epicBlue.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FilledButton(
              onPressed: bank != null && accountNumber.length == 10
                  ? () => _onContinue(context, ref, bank, accountNumber)
                  : null,
              style: FilledButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16.0.h, horizontal: 24.0.w),
                disabledForegroundColor: Colors.white,
                backgroundColor: epicBlue,
                disabledBackgroundColor: disabledButtonBgColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.0.r),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 16.0.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(width: 8.0.w),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 20.0.sp,
                  ),
                ],
              ),
            ),
          ).animateBaseButton(),
          18.0.verticalSpace,
          ],
        ),
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }

  Future<void> _onSelectBank(BuildContext context, WidgetRef ref) async {
    final banks = await ref.read(allBanksFutureProvider.future);

    if (!context.mounted) return;

    final bank = await showDialog<Bank?>(
      context: context,
      builder: (_) => _BankSelectionDialog(banks: banks),
    );

    if (bank != null) {
      ref.read(_bankStateProvider.notifier).state = bank;
    }
  }

  Future<void> _onContinue(
    BuildContext context,
    WidgetRef ref,
    Bank bank,
    String accountNumber,
  ) async {
    showSpinnerDialog(context);

    final result = await UserApiService.updateBankAccount(
      bankCode: bank.code,
      accountNumber: accountNumber,
    );

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) {
      showSnackBar(result.error!.message, SnackBarType.error);
      return;
    }

    pushNamed(context, CustomerVerificationStep2IdDocumentPage.routeName);
  }
}

class _BankSelectionDialog extends StatelessWidget {
  const _BankSelectionDialog({required this.banks});

  final List<Bank> banks;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxHeight: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Select Bank',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: banks.length,
                itemBuilder: (context, index) {
                  final bank = banks[index];
                  return ListTile(
                    title: Text(bank.name),
                    onTap: () => Navigator.pop(context, bank),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
