import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/app_buttons.dart';
import '../../../../components/page_indicator.dart';
import '../../../../components/spinner.dart';
import '../../../../components/text.dart';
import '../../../../components/text_fields.dart';
import '../../../../constants/color_constants.dart';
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
          spacing: 4.0.w,
          children: <Widget>[
            const Text('Bank Account 1/4'),
            PageIndicator(
              length: 4,
              currentIndex: 0,
              fill: true,
              height: 4.0.h,
              activeWidth: 20.0.w,
              spacing: 9.0.w,
              activeColor: epicBlue,
              inactiveColor: const Color(0xFFD3D2D4),
              inactiveBorderColor: const Color(0xFFD3D2D4),
            ),
          ],
        ),
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: .4),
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
          32.0.verticalSpace,
          AppButton.filled(
            text: 'Continue',
            padding: EdgeInsets.symmetric(vertical: 14.0.h),
            mainAxisSize: MainAxisSize.max,
            onPressed: bank != null && accountNumber.length == 10
                ? () => _onContinue(context, ref, bank, accountNumber)
                : null,
          ),
            12.0.verticalSpace,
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
